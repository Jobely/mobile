import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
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

  String? _accessToken;
  Future<String>? _refreshing;
  int _generation = 0;

  Future<bool> hasSession() async =>
      _accessToken != null || await tokens.read() != null;

  Future<JsonMap> get(String path, {Map<String, String>? query}) =>
      _authorized('GET', path, query: query);

  Future<JsonMap> post(String path, [JsonMap? body]) =>
      _authorized('POST', path, body: body);

  Future<JsonMap> put(String path, JsonMap body) =>
      _authorized('PUT', path, body: body);

  Future<JsonMap> patch(String path, JsonMap body) =>
      _authorized('PATCH', path, body: body);

  Future<void> delete(String path) => _authorized('DELETE', path);

  /// Routes ouvertes sans session (inscription, connexion, invitation).
  Future<JsonMap> public(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
  }) => _send(method, path, body: body, query: query);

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

  Future<JsonMap> _authorized(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
  }) async {
    final String token = await _token();
    try {
      return await _send(method, path, body: body, query: query, token: token);
    } on AppFailure catch (e) {
      if (e.type == AppFailureType.subscriptionInactive) {
        onSubscriptionInactive?.call();
      }
      if (e.type != AppFailureType.sessionExpired) rethrow;
    }
    // Jeton d'accès expiré : un seul renouvellement, puis un seul nouvel essai.
    return _send(
      method,
      path,
      body: body,
      query: query,
      token: await _token(rejected: token),
    );
  }

  /// Le serveur révoque la session si un jeton de renouvellement sert deux
  /// fois : toutes les requêtes en attente partagent donc le même appel.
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
      session = await _send(
        'POST',
        '/auth/refresh',
        body: <String, dynamic>{'refreshToken': refreshToken},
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

  Future<JsonMap> _send(
    String method,
    String path, {
    JsonMap? body,
    Map<String, String>? query,
    String? token,
  }) async {
    final http.Request request =
        http.Request(
            method,
            baseUrl.replace(path: path, queryParameters: query),
          )
          ..headers.addAll(<String, String>{
            'accept': 'application/json',
            'x-device-label': defaultTargetPlatform.name,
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
          .timeout(timeout);
    } on Exception {
      // Hors ligne, délai dépassé, certificat refusé : aucun détail affiché.
      throw const AppFailure(AppFailureType.network);
    }

    final JsonMap json = _decode(response);
    if (response.statusCode >= 400) {
      throw apiFailure(response.statusCode, json['code'], json['fields']);
    }
    return json;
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
