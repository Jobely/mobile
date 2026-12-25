import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';
import 'package:jobely/features/security/presentation/widgets/qr_code.dart';
import 'package:jobely/features/session/domain/app_session.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';
import 'security_fixtures.dart';

const (int, Object?) _stepUp = (
  403,
  <String, dynamic>{'code': 'password_confirmation_required'},
);

final List<String> _codes = <String>[
  for (int i = 0; i < 10; i++) 'ABCD${'ABCDEFGHIJ'[i]}-FGHIJ',
];

/// Compte et entreprise, avec les mêmes règles que le serveur.
class _Server {
  _Server({
    this.enabled = false,
    this.required = false,
    this.passwordFresh = false,
    this.permissions = const <String>{},
  });

  bool enabled;
  bool required;
  bool passwordFresh;
  bool otherDevice = true;
  String policy = 'off';
  bool memberProtected = true;

  /// Relues par l'application à l'ouverture.
  final Set<String> permissions;

  Future<(int, Object?)> call(http.Request r) async {
    final JsonMap body = r.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(r.body) as JsonMap;
    final String call = '${r.method} ${r.url.path}';
    if (call == 'POST /auth/refresh') return (200, FakeApi.session(1));
    if (call == 'GET /me') {
      return (
        200,
        meJson(
          enabled: enabled,
          codes: enabled ? 10 : 0,
          setupRequired: required && !enabled,
          permissions: permissions.toList(),
        ),
      );
    }
    if (call == 'POST /auth/confirm-password') {
      passwordFresh = body['password'] == 'Secret-1';
      return passwordFresh
          ? (204, null)
          : (400, <String, dynamic>{'code': 'current_password_invalid'});
    }
    if (call == 'GET /me/devices') return (200, _devices());
    if (call == 'GET /security') return (200, _company());
    if (call.startsWith('DELETE /me/devices')) {
      otherDevice = false;
      return (204, null);
    }
    if (!passwordFresh) return _stepUp;
    final bool codeOk = body['code'] == '123456';
    switch (call) {
      case 'POST /me/mfa/setup':
        return (
          200,
          <String, dynamic>{
            'secret': 'JBSWY3DPEHPK3PXP',
            'uri': 'otpauth://totp/Jobely:awa?secret=JBSWY3DPEHPK3PXP',
          },
        );
      case 'POST /me/mfa/confirm' || 'POST /me/mfa/recovery-codes':
        if (!codeOk) return (400, <String, dynamic>{'code': 'code_invalid'});
        enabled = true;
        return (200, <String, dynamic>{'recoveryCodes': _codes});
      case 'POST /me/mfa/disable':
        if (!codeOk) return (400, <String, dynamic>{'code': 'code_invalid'});
        enabled = false;
        return (204, null);
      case 'PUT /security':
        if (!enabled)
          return (409, <String, dynamic>{'code': 'mfa_enable_first'});
        policy = body['mfaRequired'] as String;
        return (200, _company());
      case 'POST /security/employees/e2/mfa-reset':
        memberProtected = false;
        return (204, null);
    }
    return (404, null);
  }

  JsonMap _devices() => <String, dynamic>{
    'devices': <JsonMap>[
      _device('d1', 'Google Pixel 9', current: true),
      if (otherDevice) _device('d2', 'iPhone 15'),
    ],
    'logins': <JsonMap>[
      <String, dynamic>{
        'id': '2',
        'kind': 'password_failed',
        'at': '2026-12-24T10:00:00Z',
        'label': null,
        'ip': '192.0.2.7',
      },
    ],
  };

  static JsonMap _device(String id, String label, {bool current = false}) =>
      <String, dynamic>{
        'id': id,
        'label': label,
        'company': 'Atelier',
        'since': '2026-12-01T10:00:00Z',
        'lastSeenAt': '2026-12-24T10:00:00Z',
        'current': current,
      };

  JsonMap _company() => <String, dynamic>{
    'mfaRequired': policy,
    'members': <JsonMap>[
      _member('e1', 'Awa', enabled: enabled, owner: true),
      _member('e2', 'Kossi', enabled: memberProtected),
    ],
  };

  static JsonMap _member(
    String id,
    String name, {
    required bool enabled,
    bool owner = false,
  }) => <String, dynamic>{
    'id': id,
    'firstName': name,
    'lastName': 'K.',
    'enabled': enabled,
    'deadline': null,
    'owner': owner,
  };
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _password(WidgetTester tester, String value) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(AlertDialog).last,
      matching: find.byType(TextFormField),
    ),
    value,
  );
  await _tap(tester, find.widgetWithText(FilledButton, 'Confirmer'));
}

Future<void> _otp(WidgetTester tester, String code) async {
  await tester.enterText(
    find
        .descendant(
          of: find.byType(AppOtpField),
          matching: find.byType(TextField),
        )
        .first,
    code,
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(FilledButton, 'Activer'));
}

const Set<String> _owner = <String>{
  AppPermissions.rolesManage,
  AppPermissions.subscriptionsManage,
};

void main() {
  testWidgets('activer : mot de passe, clé, code, codes de secours notés', (
    WidgetTester tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall c) async {
        if (c.method == 'Clipboard.setData') {
          copied = (c.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    final _Server server = _Server();
    await openApp(
      tester,
      FakeApi(server.call),
      AppRoutes.mfaPath,
      permissions: const <String>{},
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Activer'));
    await _password(tester, 'Secret-1');

    expect(find.text('JBSW Y3DP EHPK 3PXP'), findsOneWidget);
    await _tap(tester, find.text('Copier la clé'));
    expect(copied, 'JBSWY3DPEHPK3PXP');
    // Le message « Clé copiée » couvre un instant le bouton du bas.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('QR code pour un autre appareil'));
    expect(find.byType(QrCodeView), findsOneWidget);

    await _otp(tester, '000000');
    expect(find.textContaining('Code incorrect'), findsOneWidget);
    expect(server.enabled, isFalse);
    await _otp(tester, '123456');

    expect(find.text('Vos codes de secours'), findsOneWidget);
    expect(find.text(_codes.first), findsOneWidget);
    // Impossible de quitter la page par mégarde.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_codes.last), findsOneWidget);
    final Finder done = find.widgetWithText(FilledButton, 'Terminer');
    expect(tester.widget<FilledButton>(done).onPressed, isNull);
    await _tap(tester, find.text("J'ai gardé ces codes en lieu sûr"));
    await _tap(tester, done);

    expect(find.text('Il vous reste 10 codes de secours.'), findsOneWidget);
    expect(find.text(_codes.first), findsNothing);
  });

  testWidgets('mot de passe refusé puis abandon : rien ne commence', (
    WidgetTester tester,
  ) async {
    final FakeApi api = FakeApi(_Server().call);
    await openApp(
      tester,
      api,
      AppRoutes.mfaPath,
      permissions: const <String>{},
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Activer'));
    await _password(tester, 'faux');
    expect(find.byType(AlertDialog), findsOneWidget);
    await _tap(tester, find.text('Annuler'));
    expect(find.widgetWithText(FilledButton, 'Réessayer'), findsOneWidget);
    expect(find.byType(AppOtpField), findsNothing);
    expect(api.calls, isNot(contains('POST /me/mfa/confirm')));
  });

  testWidgets('désactiver demande un code, puis le mot de passe', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(enabled: true);
    await openApp(
      tester,
      FakeApi(server.call),
      AppRoutes.mfaPath,
      permissions: const <String>{},
    );
    await _tap(tester, find.text('Désactiver'));
    await tester.enterText(find.byType(TextFormField), '123456');
    await _tap(tester, find.widgetWithText(FilledButton, 'Désactiver'));
    expect(server.enabled, isTrue);
    await _password(tester, 'Secret-1');
    expect(server.enabled, isFalse);
    expect(find.widgetWithText(FilledButton, 'Activer'), findsOneWidget);
  });

  testWidgets("délai dépassé : seule l'activation est ouverte", (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(required: true, passwordFresh: true);
    await openApp(
      tester,
      FakeApi(server.call),
      AppRoutes.homePath,
      permissions: const <String>{},
      mfa: const MfaStatus(setupRequired: true),
    );
    expect(find.textContaining("retrouver l'accès"), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Activer'));
    await _otp(tester, '123456');
    await _tap(tester, find.text("J'ai gardé ces codes en lieu sûr"));
    await _tap(tester, find.widgetWithText(FilledButton, 'Terminer'));
    expect(find.text('Bonjour, Awa 👋'), findsOneWidget);
  });

  test('garde : mot de passe provisoire, puis protection, puis abonnement', () {
    AppSession session({bool temporary = false}) => AppSession(
      userId: 'u',
      displayName: 'Awa',
      firstName: 'Awa',
      passwordChangeRequired: temporary,
      billingRestricted: true,
      permissions: _owner,
      mfa: const MfaStatus(setupRequired: true),
    );
    expect(
      sessionGuard(AppRoutes.homePath, session(temporary: true)),
      AppRoutes.changePasswordPath,
    );
    expect(sessionGuard(AppRoutes.homePath, session()), AppRoutes.mfaPath);
    expect(sessionGuard(AppRoutes.plansPath, session()), AppRoutes.mfaPath);
    for (final String open in <String>[
      AppRoutes.mfaPath,
      AppRoutes.mfaSetupPath,
      AppRoutes.privacyPath,
      AppRoutes.contactSalesPath,
    ]) {
      expect(sessionGuard(open, session()), isNull, reason: open);
    }
    expect(sessionGuard(AppRoutes.devicesPath, null), AppRoutes.loginPath);
  });

  test('le serveur exige la protection en cours de session', () async {
    int calls = 0;
    final FakeApi api = FakeApi(
      (_) async => (403, <String, dynamic>{'code': 'mfa_setup_required'}),
    );
    final ApiClient client = ApiClient(
      baseUrl: Uri.parse('https://api.test'),
      tokens: MemoryTokenStore('r0'),
      client: _Relay(api),
      onMfaRequired: () => calls++,
      readDeviceLabel: () async => 'Google Pixel 9',
    );
    await client.openSession(FakeApi.session(1));
    await expectLater(client.get('/employees'), throwsA(anything));
    expect(calls, 1);
    expect(_Relay.lastLabel, 'Google Pixel 9');
  });

  testWidgets("appareils : l'autre téléphone se déconnecte", (
    WidgetTester tester,
  ) async {
    final FakeApi api = FakeApi(_Server().call);
    await openApp(
      tester,
      api,
      AppRoutes.devicesPath,
      permissions: const <String>{},
    );
    expect(find.text('Cet appareil'), findsOneWidget);
    expect(find.text('Mot de passe incorrect'), findsOneWidget);
    expect(find.textContaining('192.0.2.7'), findsOneWidget);
    await _tap(tester, find.byTooltip('Déconnecter'));
    expect(find.text('Déconnecter « iPhone 15 » ?'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Déconnecter'));
    expect(api.calls, contains('DELETE /me/devices/d2'));
    expect(find.text('iPhone 15'), findsNothing);
    expect(find.text('Déconnecter tous les autres'), findsNothing);
  });

  testWidgets('entreprise : règle refusée sans protection personnelle', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(passwordFresh: true, permissions: _owner);
    await openApp(
      tester,
      FakeApi(server.call),
      AppRoutes.companySecurityPath,
      permissions: _owner,
    );
    await _tap(tester, find.text('Obligatoire pour tout le monde'));
    expect(find.textContaining("Activez d'abord"), findsOneWidget);
    expect(server.policy, 'off');
  });

  testWidgets("entreprise : règle changée, protection d'un membre retirée", (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(enabled: true, permissions: _owner);
    await openApp(
      tester,
      FakeApi(server.call),
      AppRoutes.companySecurityPath,
      permissions: _owner,
    );
    await _tap(tester, find.text('Obligatoire pour les accès sensibles'));
    await _password(tester, 'Secret-1');
    expect(server.policy, 'sensitive');

    // Sa propre protection ne se réinitialise pas ici.
    await _tap(tester, find.text('Awa K.'));
    expect(find.byType(AlertDialog), findsNothing);
    await _tap(tester, find.text('Kossi K.'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Réinitialiser'));
    expect(server.memberProtected, isFalse);
    expect(find.text('Protection de Kossi K. réinitialisée'), findsOneWidget);
  });

  testWidgets('réglages : sécurité pour le propriétaire seulement', (
    WidgetTester tester,
  ) async {
    await openApp(
      tester,
      FakeApi(_Server(permissions: _owner).call),
      AppRoutes.settingsPath,
      permissions: _owner,
    );
    expect(find.text("Sécurité de l'entreprise"), findsOneWidget);
    expect(find.text("Journal d'audit"), findsNothing);
  });

  testWidgets('réglages : journal pour qui en a le droit, sans la sécurité', (
    WidgetTester tester,
  ) async {
    const Set<String> rights = <String>{
      AppPermissions.rolesManage,
      AppPermissions.auditView,
    };
    await openApp(
      tester,
      FakeApi(_Server(permissions: rights).call),
      AppRoutes.settingsPath,
      permissions: rights,
    );
    expect(find.text("Sécurité de l'entreprise"), findsNothing);
    expect(find.text("Journal d'audit"), findsOneWidget);
  });
}

class _Relay extends http.BaseClient {
  _Relay(this.api);

  final FakeApi api;
  static String? lastLabel;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastLabel = request.headers['x-device-label'];
    final (int status, Object? body) = await api.handler(
      request as http.Request,
    );
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
    );
  }
}
