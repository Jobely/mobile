import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/network/device_label.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';
import 'package:jobely/features/authentication/presentation/pages/login_page.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';
import 'security_fixtures.dart';

/// Compte protégé et rattaché à deux entreprises.
class _Server {
  final List<JsonMap> logins = <JsonMap>[];

  Future<(int, Object?)> call(dynamic r) async {
    switch ('${r.method} ${r.url.path}') {
      case 'POST /auth/login':
        final JsonMap b = jsonDecode(r.body as String) as JsonMap;
        logins.add(b);
        if (b['code'] == null)
          return (200, <String, dynamic>{'status': 'mfa_required'});
        if (b['code'] != '123456' && b['code'] != 'ABCDE-FGHIJ') {
          return (400, <String, dynamic>{'code': 'code_invalid'});
        }
        if (b['companyId'] == null) {
          return (
            200,
            <String, dynamic>{
              'status': 'company_selection_required',
              'companies': <JsonMap>[
                <String, dynamic>{'companyId': 'c1', 'displayName': 'Atelier'},
                <String, dynamic>{'companyId': 'c2', 'displayName': 'Boutique'},
              ],
            },
          );
        }
        return (200, FakeApi.session(1));
      case 'GET /me':
        return (200, meJson());
      default:
        return (404, null);
    }
  }
}

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), ' awa@atelier.tg ');
  await tester.enterText(find.byType(TextFormField).at(1), 'Secret-1');
  await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
  await tester.pumpAndSettle();
}

Future<void> _typeCode(WidgetTester tester, String code) async {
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
  await tester.tap(find.widgetWithText(FilledButton, 'Se connecter').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mot de passe, code, entreprise : la demande est complétée', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    final FakeApi api = FakeApi(server.call, refreshToken: null);
    await openApp(
      tester,
      api,
      AppRoutes.loginPath,
      permissions: const <String>{},
      signedIn: false,
    );
    await _login(tester);
    expect(find.text('Double authentification'), findsOneWidget);
    expect(api.tokens.value, isNull);

    await _typeCode(tester, '000000');
    expect(
      find.text('Code incorrect. Vérifiez les chiffres saisis.'),
      findsOneWidget,
    );

    await _typeCode(tester, '123456');
    expect(find.text("Choisissez l'entreprise"), findsOneWidget);
    expect(api.tokens.value, isNull);

    await tester.tap(find.text('Boutique'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour, Awa 👋'), findsOneWidget);
    expect(api.tokens.value, 'r1');
    expect(server.logins.last, <String, dynamic>{
      'email': 'awa@atelier.tg',
      'password': 'Secret-1',
      'code': '123456',
      'companyId': 'c2',
    });
  });

  testWidgets('code de secours, et retour sans erreur à la connexion', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await openApp(
      tester,
      FakeApi(server.call, refreshToken: null),
      AppRoutes.loginPath,
      permissions: const <String>{},
      signedIn: false,
    );
    await _login(tester);
    await _typeCode(tester, '000000');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.textContaining('Code incorrect'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Utiliser un code de secours'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'ABCDE');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Saisissez les 6 chiffres du code, ou un code de secours.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).last, 'ABCDE-FGHIJ');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter').last);
    await tester.pumpAndSettle();
    expect(server.logins.last['code'], 'ABCDE-FGHIJ');
    expect(find.text("Choisissez l'entreprise"), findsOneWidget);
  });

  test("les étapes n'ont pas de sens sans mot de passe saisi", () {
    const SignInRequest request = SignInRequest(email: 'a', password: 'p');
    expect(signInGuard(AppRoutes.loginCodePath, null), AppRoutes.loginPath);
    expect(signInGuard(AppRoutes.loginCodePath, request), isNull);
    expect(
      signInGuard(AppRoutes.loginCompanyPath, request),
      AppRoutes.loginPath,
    );
    expect(signInGuard(AppRoutes.loginPath, null), isNull);
  });

  test('forme des codes', () {
    for (final String ok in <String>['123456', 'ABCDE-FGHIJ', 'abcdefghij']) {
      expect(Validators.secondFactor(ok), isNull, reason: ok);
    }
    for (final String bad in <String>['', '12345', 'ABCDE-FGH1J', '1234567']) {
      expect(Validators.secondFactor(bad), isNotNull, reason: bad);
    }
  });

  test("nom de l'appareil : modèle, caractères simples, longueur bornée", () {
    expect(deviceModel('samsung', 'SM-A155F'), 'Samsung SM-A155F');
    expect(deviceModel('Google', 'Google Pixel 9'), 'Google Pixel 9');
    expect(deviceModel('', 'iPhone 15'), 'iPhone 15');
    expect(deviceModel('é', 'Modèle\r\nX: 1'), 'ModleX: 1');
    expect(deviceModel('a', 'b' * 100).length, 60);
    expect(deviceModel('Samsung', '你好'), '');
  });
}
