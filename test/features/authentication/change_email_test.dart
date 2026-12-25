import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/authentication/presentation/pages/change_email_page.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_email_page.dart';
import 'package:jobely/features/profile/presentation/pages/profile_page.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const String _address = 'awa@demo.test';
const String _target = 'awa.koffi@demo.test';

void main() {
  late Map<String, (int, Object?)> replies;
  late FakeApi api;
  late bool verified;

  setUp(() {
    verified = true;
    replies = <String, (int, Object?)>{};
    api = FakeApi((http.Request r) async {
      final (int, Object?)? reply = replies[r.url.path];
      if (reply != null) return reply;
      return switch (r.url.path) {
        '/auth/refresh' => (200, FakeApi.session(1)),
        '/me' => (
          200,
          <String, Object?>{
            'user': <String, Object>{
              'id': 'u1',
              'email': _address,
              'emailVerified': verified,
            },
            'company': <String, String>{'id': 'c1', 'displayName': 'Atelier'},
            'employee': <String, String>{
              'firstName': 'Awa',
              'lastName': 'Koffi',
            },
            'permissions': <String>[],
            'subscriptionActive': true,
          },
        ),
        '/me/email/code' => (
          200,
          <String, dynamic>{
            'email':
                (jsonDecode(r.body) as Map<String, dynamic>)['email'] ??
                _address,
          },
        ),
        '/me/email/verify' || '/auth/confirm-password' => (204, null),
        _ => (404, <String, dynamic>{'code': 'not_found'}),
      };
    });
  });

  void refuse(String path, int status, String code) =>
      replies[path] = (status, <String, dynamic>{'code': code});

  List<Object?> sent(String path) => <Object?>[
    for (final http.Request r in api.requests)
      if (r.url.path == path) jsonDecode(r.body),
  ];

  Future<void> openProfile(WidgetTester tester) => openApp(
    tester,
    api,
    AppRoutes.profilePath,
    permissions: <String>{},
    email: _address,
    emailVerified: verified,
  );

  Future<void> send(WidgetTester tester, String email) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer le code'));
    await tester.pumpAndSettle();
  }

  testWidgets('du profil au profil : mot de passe redemandé, code, nouvelle '
      'adresse affichée', (WidgetTester tester) async {
    await openProfile(tester);
    expect(find.text('À confirmer'), findsNothing);
    await tester.tap(find.text(_address));
    await tester.pumpAndSettle();
    expect(find.textContaining('actuelle est $_address'), findsOneWidget);
    expect(sent('/me/email/code'), isEmpty);

    refuse('/me/email/code', 403, 'password_confirmation_required');
    await send(tester, ' Awa.Koffi@demo.test ');
    expect(find.text('Confirmez votre mot de passe'), findsOneWidget);
    replies.clear();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Motdepasse-Solide-2026',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Confirmer'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('a été envoyé à $_target'), findsOneWidget);
    // La saisie du code reprend l'envoi, elle n'en demande pas un autre.
    expect(sent('/me/email/code'), <Object>[
      <String, dynamic>{'email': _target},
      <String, dynamic>{'email': _target},
    ]);

    await tester.enterText(find.byType(TextField).first, '042917');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmer'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text(_target), findsOneWidget);
    expect(find.text(_address), findsNothing);
  });

  testWidgets('adresse refusée : le message est affiché, on reste', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);
    await tester.tap(find.text(_address));
    await tester.pumpAndSettle();
    await send(tester, 'pas-une-adresse');
    expect(sent('/me/email/code'), isEmpty);
    refuse('/me/email/code', 409, 'email_unavailable');
    await send(tester, _target);
    expect(find.textContaining('ne peut pas être utilisée'), findsOneWidget);
    refuse('/me/email/code', 409, 'email_already_verified');
    await send(tester, _address);
    expect(find.textContaining('déjà confirmée'), findsOneWidget);
    expect(find.byType(ChangeEmailPage), findsOneWidget);
  });

  testWidgets("abandonner la saisie du code : l'adresse reste l'ancienne", (
    WidgetTester tester,
  ) async {
    await openProfile(tester);
    await tester.tap(find.text(_address));
    await tester.pumpAndSettle();
    await send(tester, _target);
    // Se raviser et donner l'adresse actuelle : signalé, sans quitter la page.
    refuse('/me/email/code', 409, 'email_already_verified');
    await tester.tap(find.text("Cette adresse n'est pas la bonne ?"));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      _address,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer le code'));
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailPage), findsOneWidget);
    expect(find.textContaining('déjà confirmée'), findsOneWidget);

    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text(_address), findsOneWidget);
  });

  testWidgets('adresse à confirmer : le profil ouvre la confirmation', (
    WidgetTester tester,
  ) async {
    verified = false;
    await openProfile(tester);
    expect(find.text('À confirmer'), findsOneWidget);
    await tester.tap(find.text(_address));
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailPage), findsOneWidget);
    expect(find.textContaining('a été envoyé à $_address'), findsOneWidget);
  });

  test('la page exige une session', () {
    expect(sessionGuard(AppRoutes.changeEmailPath, null), AppRoutes.loginPath);
  });
}
