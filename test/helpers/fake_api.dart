import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/network/token_store.dart';

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String refreshToken) async => value = refreshToken;

  @override
  Future<void> clear() async => value = null;
}

typedef ApiHandler = Future<(int, Object?)> Function(http.Request request);

/// API fictive : enregistre les requêtes et répond comme le serveur.
class FakeApi {
  FakeApi(this.handler, {String? refreshToken = 'r0'})
    : tokens = MemoryTokenStore(refreshToken);

  final ApiHandler handler;
  final MemoryTokenStore tokens;
  final List<http.Request> requests = <http.Request>[];
  int expired = 0;
  int restricted = 0;

  late final ApiClient client = ApiClient(
    baseUrl: Uri.parse('https://api.test'),
    tokens: tokens,
    onSessionExpired: () => expired++,
    onSubscriptionInactive: () => restricted++,
    client: MockClient((http.Request request) async {
      requests.add(request);
      final (int status, Object? body) = await handler(request);
      if (body is SharedDocument) {
        return http.Response.bytes(
          body.bytes,
          status,
          headers: <String, String>{
            'content-type': '${body.mimeType}; charset=utf-8',
            'content-disposition': 'attachment; filename="${body.name}"',
          },
        );
      }
      return http.Response.bytes(
        body == null ? <int>[] : utf8.encode(jsonEncode(body)),
        status,
      );
    }),
  );

  List<String> get calls => <String>[
    for (final http.Request r in requests) '${r.method} ${r.url.path}',
  ];

  static JsonMap session(int n) => <String, dynamic>{
    'status': 'authenticated',
    'accessToken': 'a$n',
    'refreshToken': 'r$n',
  };
}
