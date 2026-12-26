import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_failure.dart';
import 'package:jobely/core/network/token_store.dart';

typedef JsonMap = Map<String, dynamic>;

/// Accès HTTP à l'API Jobely : jetons, renouvellement de session et traduction
/// des erreurs. Rien n'est journalisé (mots de passe, jetons, données RH).
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokens,
    http.Client? client,
    this.onSessionExpired,
    this.onSubscriptionInactive,
    this.onMfaRequired,
    this.readDeviceLabel,
    this.readLanguage,
    this.timeout = const Duration(seconds: 20),
  }) : _http = client ?? http.Client();

  final Uri baseUrl;
  final TokenStore tokens;
  final http.Client _http;
  final Duration timeout;

  /// Le serveur a mis fin à la session : retour à la connexion.
  final VoidCallback? onSessionExpired;

  /// Le serveur refuse l'opération : essai terminé ou abonnement inactif.
  final VoidCallback? onSubscriptionInactive;

  /// Le serveur refuse l'opération : double authentification à activer.
  final VoidCallback? onMfaRequired;

  /// Nom de cet appareil, pour que l'utilisateur le reconnaisse dans sa liste.
  final Future<String> Function()? readDeviceLabel;

  /// Langue de l'application, pour les textes fournis par Jobely.
  final String Function()? readLanguage;
  late final Future<String> _deviceLabel =
      readDeviceLabel?.call() ??
      Future<String>.value(defaultTargetPlatform.name);

  String? _accessToken;
  Future<String>? _refreshing;
  int _generation = 0;

  Future<bool> hasSession() async =>
      _accessToken != null || await tokens.read() != null;

  Future<JsonMap> get(String path, {Map<String, String>? query}) =>
      _json('GET', path, query: query);

  /// Télécharge un document ; son nom est choisi par le serveur.
  Future<SharedDocument> download(
    String path, {
    Map<String, String>? query,
  }) async {
    final http.Response r = await _authorized('GET', path, query: query);
    // Lettres, chiffres, point et tiret seulement : jamais un chemin.
    final String? name = RegExp(r'filename="([\w-]+\.\w+)"')
        .firstMatch(r.headers['content-disposition'] ?? '')
        ?.group(1);
    if (name == null || r.bodyBytes.isEmpty) {
      throw const AppFailure(AppFailureType.unknown);
    }
    return (
      name: name,
      mimeType: (r.headers['content-type'] ?? 'application/octet-stream')
          .split(';')
          .first,
      bytes: r.bodyBytes,
    );
  }

  Future<JsonMap> post(String path, [JsonMap? body]) =>
      _json('POST', path, body: body);

  /// Pour une réponse que le serveur met plus longtemps à préparer.
  Future<JsonMap> postSlow(
    String path,
    JsonMap body, {
    required Duration timeout,
  }) => _json('POST', path, body: body, timeout: timeout);

  Future<JsonMap> put(String path, JsonMap body) =>
      _json('PUT', path, body: body);

  Future<JsonMap> patch(String path, JsonMap body) =>
      _json('PATCH', path, body: body);

  Future<void> delete(String path) => _json('DELETE', path);

  /// Routes ouvertes sans session (inscription, connexion, invitation).
  Future<JsonMap> public(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
  }) async => _decode(await _send(method, path, body: body, query: query));

  /// Enregistre la session renvoyée par l'inscription, la connexion ou
  /// l'acceptation d'une invitation.
  Future<void> openSession(JsonMap session) async {
    _generation++;
    await tokens.write(session['refreshToken'] as String);
    _accessToken = session['accessToken'] as String;
  }

  Future<void> closeSession() async {
    _generation++;
    _accessToken = null;
    await tokens.clear();
  }

  Future<JsonMap> _json(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
    Duration? timeout,
  }) async => _decode(
    await _authorized(method, path, body: body, query: query, timeout: timeout),
  );

  Future<http.Response> _authorized(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
    Duration? timeout,
  }) async {
    final String token = await _token();
    try {
      return await _send(
        method,
        path,
        body: body,
        query: query,
        token: token,
        timeout: timeout,
      );
    } on AppFailure catch (e) {
      if (e.type == AppFailureType.subscriptionInactive) {
        onSubscriptionInactive?.call();
      }
      if (e.type == AppFailureType.mfaSetupRequired) onMfaRequired?.call();
      if (e.type != AppFailureType.sessionExpired) rethrow;
    }
    // Jeton d'accès expiré : un seul renouvellement, puis un seul nouvel essai.
    return _send(
      method,
      path,
      body: body,
      query: query,
      token: await _token(rejected: token),
      timeout: timeout,
    );
  }

  /// Un jeton de renouvellement ne sert qu'une fois, sauf si la réponse s'est
  /// perdue : toutes les requêtes en attente partagent donc le même appel.
  Future<String> _token({String? rejected}) {
    final String? current = _accessToken;
    if (current != null && current != rejected) {
      return Future<String>.value(current);
    }
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<String> _refresh() async {
    final int generation = _generation;
    final String? refreshToken = await tokens.read();
    if (refreshToken == null) {
      throw const AppFailure(AppFailureType.sessionExpired);
    }
    final JsonMap session;
    try {
      session = _decode(
        await _send(
          'POST',
          '/auth/refresh',
          body: <String, dynamic>{'refreshToken': refreshToken},
        ),
      );
    } on AppFailure catch (e) {
      if (e.type == AppFailureType.sessionExpired &&
          generation == _generation) {
        await closeSession();
        onSessionExpired?.call();
      }
      rethrow; // réseau indisponible : la session est conservée
    }
    // Déconnexion pendant l'appel : ne pas faire revivre la session.
    if (generation != _generation) {
      throw const AppFailure(AppFailureType.sessionExpired);
    }
    await tokens.write(session['refreshToken'] as String);
    return _accessToken = session['accessToken'] as String;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
    String? token,
    Duration? timeout,
  }) async {
    final http.Request request =
        http.Request(
            method,
            baseUrl.replace(path: path, queryParameters: query),
          )
          ..headers.addAll(<String, String>{
            'accept': 'application/json',
            'accept-language': readLanguage?.call() ?? 'fr',
            'x-device-label': await _deviceLabel,
            if (token != null) 'authorization': 'Bearer $token',
          });
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout ?? this.timeout);
    } on Exception {
      // Hors ligne, délai dépassé, certificat refusé : aucun détail affiché.
      throw const AppFailure(AppFailureType.network);
    }

    if (response.statusCode >= 400) {
      final JsonMap json = _decode(response);
      throw apiFailure(response.statusCode, json['code'], json['fields']);
    }
    return response;
  }

  static JsonMap _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return <String, dynamic>{};
    try {
      final Object? json = jsonDecode(utf8.decode(response.bodyBytes));
      return json is JsonMap ? json : <String, dynamic>{};
    } on FormatException {
      if (response.statusCode >= 400) return <String, dynamic>{};
      throw const AppFailure(AppFailureType.unknown);
    }
  }
}

/// Fournie par `apiOverrides()` quand une adresse d'API est configurée.
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>(
  (Ref ref) => throw StateError('API non configurée'),
);
