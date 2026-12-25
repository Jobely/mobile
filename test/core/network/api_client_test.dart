import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/network/api_config.dart';

import '../../helpers/fake_api.dart';

Matcher _fails(AppFailureType type) =>
    throwsA(isA<AppFailure>().having((AppFailure f) => f.type, 'type', type));

void main() {
  /// Serveur qui refuse la réutilisation d'un jeton, comme la vraie API.
  FakeApi rotating() {
    int n = 0;
    return FakeApi((http.Request r) async {
      if (r.url.path == '/auth/refresh') {
        final Object? sent = (jsonDecode(r.body) as JsonMap)['refreshToken'];
        if (sent != 'r$n') {
          return (401, <String, dynamic>{'code': 'refresh_reuse_detected'});
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return (200, FakeApi.session(++n));
      }
      if (r.headers['authorization'] != 'Bearer a$n') {
        return (401, <String, dynamic>{'code': 'session_revoked'});
      }
      return (200, <String, dynamic>{'ok': true});
    });
  }

  test(
    'requêtes simultanées : un seul renouvellement, session conservée',
    () async {
      final FakeApi api = rotating();
      await Future.wait(<Future<JsonMap>>[
        for (int i = 0; i < 5; i++) api.client.get('/me'),
      ]);
      expect(
        api.calls.where((String c) => c == 'POST /auth/refresh'),
        hasLength(1),
      );
      expect(api.tokens.value, 'r1');
      expect(api.expired, 0);
    },
  );

  test(
    "jeton d'accès expiré : renouvelé puis requête rejouée une fois",
    () async {
      final FakeApi api = rotating();
      await api.client.openSession(<String, dynamic>{
        'accessToken': 'périmé',
        'refreshToken': 'r0',
      });
      await Future.wait(<Future<JsonMap>>[
        api.client.get('/me'),
        api.client.get('/subscription'),
      ]);
      expect(
        api.calls.where((String c) => c == 'POST /auth/refresh'),
        hasLength(1),
      );
    },
  );

  test('session révoquée : jeton effacé et retour à la connexion', () async {
    final FakeApi api = FakeApi(
      (http.Request r) async =>
          (401, <String, dynamic>{'code': 'invalid_refresh_token'}),
    );
    await expectLater(
      api.client.get('/me'),
      _fails(AppFailureType.sessionExpired),
    );
    expect(api.tokens.value, isNull);
    expect(api.expired, 1);
  });

  test(
    'réponse perdue : le même jeton est renvoyé au prochain essai',
    () async {
      final List<Object?> sent = <Object?>[];
      final FakeApi api = FakeApi((http.Request r) async {
        if (r.url.path != '/auth/refresh') {
          return (200, <String, dynamic>{'ok': true});
        }
        sent.add((jsonDecode(r.body) as JsonMap)['refreshToken']);
        // Le serveur a renouvelé la session, mais la réponse n'arrive pas.
        if (sent.length == 1) throw http.ClientException('réseau coupé');
        return (200, FakeApi.session(2));
      });
      await expectLater(api.client.get('/me'), _fails(AppFailureType.network));
      expect(await api.client.get('/me'), <String, dynamic>{'ok': true});
      expect(sent, hasLength(2));
      expect(sent.toSet(), hasLength(1));
      expect(api.tokens.value, 'r2');
      expect(api.expired, 0);
    },
  );

  test('hors ligne ou serveur en panne : la session est conservée', () async {
    final FakeApi offline = FakeApi(
      (http.Request r) async => throw http.ClientException('hors ligne'),
    );
    await expectLater(
      offline.client.get('/me'),
      _fails(AppFailureType.network),
    );
    final FakeApi broken = FakeApi((http.Request r) async => (503, null));
    await expectLater(broken.client.get('/me'), _fails(AppFailureType.unknown));
    for (final FakeApi api in <FakeApi>[offline, broken]) {
      expect(api.tokens.value, 'r0');
      expect(api.expired, 0);
    }
  });

  test("une déconnexion pendant un renouvellement n'est pas annulée", () async {
    final Completer<void> gate = Completer<void>();
    final FakeApi api = FakeApi((http.Request r) async {
      await gate.future;
      return (200, FakeApi.session(1));
    });
    final Future<JsonMap> pending = api.client.get('/me');
    final Future<void> check = expectLater(
      pending,
      _fails(AppFailureType.sessionExpired),
    );
    await pumpEventQueue();
    await api.client.closeSession();
    gate.complete();
    await check;
    expect(api.tokens.value, isNull);
  });

  test("les codes de l'API deviennent des échecs affichables", () async {
    const Map<(int, String?), AppFailureType> cases =
        <(int, String?), AppFailureType>{
          (401, 'invalid_credentials'): AppFailureType.invalidCredentials,
          (409, 'email_unavailable'): AppFailureType.emailUnavailable,
          (409, 'employee_limit_reached'): AppFailureType.planLimitReached,
          (402, 'subscription_restricted'): AppFailureType.subscriptionInactive,
          (403, 'permission_denied'): AppFailureType.forbidden,
          (429, null): AppFailureType.rateLimited,
          (500, 'inconnu'): AppFailureType.unknown,
        };
    for (final MapEntry<(int, String?), AppFailureType> c in cases.entries) {
      final FakeApi api = FakeApi(
        (http.Request r) async =>
            (c.key.$1, <String, dynamic>{'code': c.key.$2}),
      );
      await expectLater(api.client.public('POST', '/x'), _fails(c.value));
    }
  });

  test('abonnement inactif : signalé à la session', () async {
    final FakeApi api = FakeApi(
      (http.Request r) async => r.url.path == '/auth/refresh'
          ? (200, FakeApi.session(1))
          : (402, <String, dynamic>{'code': 'subscription_restricted'}),
    );
    await expectLater(
      api.client.get('/employees'),
      _fails(AppFailureType.subscriptionInactive),
    );
    expect(api.restricted, 1);
  });

  test('http refusé hors debug', () {
    expect(
      () => ApiConfig.parse('http://api.test', allowHttp: false),
      throwsStateError,
    );
    expect(
      ApiConfig.parse('https://api.test', allowHttp: false).host,
      'api.test',
    );
    expect(
      () => ApiConfig.parse('api.test', allowHttp: true),
      throwsStateError,
    );
  });
}
