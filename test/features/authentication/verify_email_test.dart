import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_email_page.dart';
import 'package:jobely/features/home/presentation/pages/home_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/plan_selection_page.dart';
import 'package:jobely/features/team_invitations/presentation/pages/invite_team_page.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const String _address = 'awa@demo.test';

void main() {
  late Map<String, (int, Object?)> replies;
  late FakeApi api;

  setUp(() {
    replies = <String, (int, Object?)>{};
    api = FakeApi((http.Request r) async {
      final (int, Object?)? reply = replies[r.url.path];
      if (reply != null) return reply;
      return switch (r.url.path) {
        '/auth/refresh' => (200, FakeApi.session(1)),
        // L'adresse utilisée est toujours celle que renvoie le serveur.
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

  Future<void> open(WidgetTester tester, String location) => openApp(
    tester,
    api,
    location,
    permissions: <String>{
      AppPermissions.subscriptionsManage,
      AppPermissions.employeesCreate,
    },
    email: _address,
    emailVerified: false,
  );

  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, '042917');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmer'));
    await tester.pumpAndSettle();
  }

  testWidgets("inscription : le code part à l'ouverture, puis on choisit la "
      'formule', (WidgetTester tester) async {
    await open(tester, AppRoutes.verifyEmailPath);
    expect(find.textContaining('a été envoyé à $_address'), findsOneWidget);
    expect(sent('/me/email/code'), <Object>[<String, dynamic>{}]);
    await enterCode(tester);
    expect(find.byType(SnackBar), findsNothing);
    expect(sent('/me/email/verify'), <Object>[
      <String, dynamic>{'code': '042917'},
    ]);
    expect(find.byType(PlanSelectionPage), findsOneWidget);
  });

  testWidgets('inscription : « Plus tard » continue sans vérifier', (
    WidgetTester tester,
  ) async {
    await open(tester, AppRoutes.verifyEmailPath);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanSelectionPage), findsOneWidget);
    expect(sent('/me/email/verify'), isEmpty);
  });

  testWidgets("envoi impossible : l'écran le dit, permet de réessayer ou de "
      'continuer', (WidgetTester tester) async {
    refuse('/me/email/code', 502, 'email_send_failed');
    await open(tester, AppRoutes.verifyEmailPath);
    expect(find.textContaining("n'a pas pu être envoyé"), findsOneWidget);
    expect(find.textContaining('a été envoyé à'), findsNothing);
    replies.clear();
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();
    expect(find.textContaining('a été envoyé à $_address'), findsOneWidget);
    expect(find.text('Plus tard'), findsOneWidget);
  });

  testWidgets('code faux, puis expiré : le message change, on reste', (
    WidgetTester tester,
  ) async {
    await open(tester, AppRoutes.verifyEmailPath);
    refuse('/me/email/verify', 400, 'code_invalid');
    await enterCode(tester);
    expect(find.textContaining('Code incorrect'), findsOneWidget);
    refuse('/me/email/verify', 400, 'code_expired');
    await enterCode(tester);
    expect(find.textContaining("n'est plus valable"), findsOneWidget);
    expect(find.byType(VerifyEmailPage), findsOneWidget);
  });

  testWidgets('adresse mal saisie : mot de passe redemandé, nouveau code, '
      "l'adresse suit dans l'application", (WidgetTester tester) async {
    await open(tester, AppRoutes.homePath);
    await tester.tap(find.text('Confirmer mon adresse'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Cette adresse n'est pas la bonne ?"));
    await tester.pumpAndSettle();
    final Finder field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(field, 'pas-une-adresse');
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer le code'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    refuse('/me/email/code', 403, 'password_confirmation_required');
    await tester.enterText(field, ' Awa.Koffi@demo.test ');
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer le code'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmez votre mot de passe'), findsOneWidget);
    replies.clear();
    await tester.enterText(field, 'Motdepasse-Solide-2026');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Confirmer'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('a été envoyé à awa.koffi@demo.test'),
      findsOneWidget,
    );
    await enterCode(tester);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Confirmer mon adresse'), findsNothing);
  });

  testWidgets('déjà confirmée depuis un autre appareil : le rappel disparaît', (
    WidgetTester tester,
  ) async {
    await open(tester, AppRoutes.homePath);
    refuse('/me/email/code', 409, 'email_already_verified');
    await tester.tap(find.text('Confirmer mon adresse'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Confirmer mon adresse'), findsNothing);
  });

  testWidgets(
    'rouvrir la page reprend le code déjà envoyé, sans en redemander',
    (WidgetTester tester) async {
      await open(tester, AppRoutes.homePath);
      for (int i = 0; i < 2; i++) {
        await tester.tap(find.text('Confirmer mon adresse'));
        await tester.pumpAndSettle();
        expect(find.textContaining('a été envoyé à $_address'), findsOneWidget);
        if (i == 0) {
          await tester.tap(find.text('Retour'));
          await tester.pumpAndSettle();
        }
      }
      expect(sent('/me/email/code'), hasLength(1));
      await enterCode(tester);
      expect(find.text('Adresse e-mail confirmée.'), findsOneWidget);
      expect(find.byType(HomePage), findsOneWidget);
    },
  );

  testWidgets('inviter : le rappel est affiché', (WidgetTester tester) async {
    replies['/employees'] = (
      200,
      <String, dynamic>{'items': <Object>[], 'total': 0},
    );
    replies['/subscription'] = (
      200,
      <String, dynamic>{
        'state': 'trialing',
        'employees': 1,
        'employeeLimit': 10,
      },
    );
    await open(tester, AppRoutes.inviteTeamPath);
    expect(find.byType(InviteTeamPage), findsOneWidget);
    expect(find.text('Confirmer mon adresse'), findsOneWidget);
  });
}
