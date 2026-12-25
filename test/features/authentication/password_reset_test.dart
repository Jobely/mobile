import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/password_updated_page.dart';
import 'package:jobely/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_code_page.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const String _password = 'Nouveau-Motdepasse-2027';

void main() {
  /// Réponses du serveur, modifiables pendant le test.
  late Map<String, (int, Object?)> replies;
  late FakeApi api;

  setUp(() {
    replies = <String, (int, Object?)>{
      '/auth/password-reset': (204, null),
      '/auth/password-reset/verify': (
        200,
        <String, dynamic>{'resetToken': 'jeton-de-test'},
      ),
      '/auth/password-reset/complete': (204, null),
    };
    api = FakeApi((http.Request r) async => replies[r.url.path] ?? (404, null));
  });

  void refuse(String path, int status, String code, [List<Object>? fields]) =>
      replies[path] = (
        status,
        <String, dynamic>{'code': code, 'fields': ?fields},
      );

  List<(String, JsonMap)> sent() => <(String, JsonMap)>[
    for (final http.Request r in api.requests)
      if (r.url.path.startsWith('/auth/password-reset'))
        (r.url.path, jsonDecode(r.body) as JsonMap),
  ];

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  Future<void> askCode(WidgetTester tester) async {
    await openApp(
      tester,
      api,
      AppRoutes.forgotPasswordPath,
      permissions: const <String>{},
    );
    await tester.enterText(find.byType(TextFormField), ' awa@demo.test ');
    await press(tester, 'Envoyer le code');
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField).first, code);
    await tester.pumpAndSettle();
    await press(tester, 'Vérifier');
  }

  Future<void> enterPassword(WidgetTester tester) async {
    for (int i = 0; i < 2; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), _password);
    }
    await press(tester, 'Mettre à jour');
  }

  testWidgets('adresse, code, nouveau mot de passe : le serveur décide de '
      'chaque étape', (WidgetTester tester) async {
    await askCode(tester);
    expect(find.byType(VerifyCodePage), findsOneWidget);
    // Rien n'affirme que le compte existe.
    expect(
      find.textContaining('Si un compte existe pour awa@demo.test'),
      findsOneWidget,
    );
    await enterCode(tester, '042917');
    expect(find.byType(ResetPasswordPage), findsOneWidget);
    await enterPassword(tester);
    expect(find.byType(PasswordUpdatedPage), findsOneWidget);
    expect(
      sent(),
      <(String, Matcher)>[
            (
              '/auth/password-reset',
              equals(<String, dynamic>{'email': 'awa@demo.test'}),
            ),
            (
              '/auth/password-reset/verify',
              equals(<String, dynamic>{
                'email': 'awa@demo.test',
                'code': '042917',
              }),
            ),
            (
              '/auth/password-reset/complete',
              equals(<String, dynamic>{
                'resetToken': 'jeton-de-test',
                'newPassword': _password,
              }),
            ),
          ]
          .map(
            (r) => isA<(String, JsonMap)>()
                .having((v) => v.$1, 'route', r.$1)
                .having((v) => v.$2, 'corps', r.$2),
          )
          .toList(),
    );
  });

  testWidgets('code faux puis expiré : on reste sur la page, avec le bon '
      'message', (WidgetTester tester) async {
    await askCode(tester);
    refuse('/auth/password-reset/verify', 400, 'code_invalid');
    await enterCode(tester, '111111');
    expect(find.textContaining('Code incorrect'), findsOneWidget);
    refuse('/auth/password-reset/verify', 400, 'code_expired');
    await press(tester, 'Vérifier');
    expect(find.textContaining("n'est plus valable"), findsOneWidget);
    expect(find.byType(VerifyCodePage), findsOneWidget);
  });

  testWidgets('le code se redemande après 30 secondes', (
    WidgetTester tester,
  ) async {
    await askCode(tester);
    expect(find.text('Renvoyer le code'), findsNothing);
    await tester.pump(const Duration(seconds: 31));
    for (int i = 0; i < 31; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.text('Renvoyer le code'));
    await tester.pumpAndSettle();
    expect(sent().map((r) => r.$1), <String>[
      '/auth/password-reset',
      '/auth/password-reset',
    ]);
  });

  testWidgets('trop de demandes ou envoi impossible : on ne passe pas à la '
      'suite', (WidgetTester tester) async {
    refuse('/auth/password-reset', 429, 'rate_limited');
    await askCode(tester);
    expect(find.textContaining('Trop de tentatives'), findsOneWidget);
    refuse('/auth/password-reset', 503, 'email_not_configured');
    await press(tester, 'Envoyer le code');
    expect(find.textContaining("n'est pas encore disponible"), findsOneWidget);
    expect(find.byType(ForgotPasswordPage), findsOneWidget);
  });

  testWidgets('mot de passe refusé ou délai dépassé : expliqué, puis retour '
      'à la demande', (WidgetTester tester) async {
    await askCode(tester);
    await enterCode(tester, '042917');
    refuse('/auth/password-reset/complete', 400, 'validation_error', <Object>[
      <String, dynamic>{
        'field': 'newPassword',
        'rules': <String>['isDifferent'],
      },
    ]);
    await enterPassword(tester);
    expect(find.textContaining("différent de l'actuel"), findsOneWidget);
    refuse('/auth/password-reset/complete', 400, 'code_expired');
    await press(tester, 'Mettre à jour');
    expect(find.textContaining("n'est plus valable"), findsOneWidget);
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordPage), findsOneWidget);
  });
}
