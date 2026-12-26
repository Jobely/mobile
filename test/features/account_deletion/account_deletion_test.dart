import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/session/data/api_session.dart';
import 'package:jobely/features/session/domain/app_session.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

class _Server {
  _Server({this.owner = false});

  bool owner;
  String? plannedAt;
  bool wrongPassword = false;

  late final FakeApi api = FakeApi((http.Request r) async {
    final String call = '${r.method} ${r.url.path}';
    switch (call) {
      case 'POST /auth/refresh':
        return (200, FakeApi.session(1));
      case 'POST /auth/confirm-password':
        return wrongPassword
            ? (401, <String, dynamic>{'code': 'current_password_invalid'})
            : (204, null);
      case 'GET /me/deletion':
        return (
          200,
          <String, dynamic>{
            'effect': owner ? 'company' : 'account',
            'days': 30,
            'plannedAt': plannedAt,
            'companies': <JsonMap>[
              if (owner)
                <String, dynamic>{
                  'name': 'Atelier',
                  'people': 12,
                  'keepsInvoices': true,
                },
            ],
          },
        );
      case 'POST /me/deletion':
        if (!owner) return (200, <String, dynamic>{'status': 'deleted'});
        plannedAt = '2027-01-25T12:00:00.000Z';
        return (
          200,
          <String, dynamic>{
            'status': 'planned',
            'plannedAt': plannedAt,
            'companies': <String>['Atelier'],
          },
        );
      case 'DELETE /me/deletion':
        plannedAt = null;
        return (204, null);
      default:
        return (404, <String, dynamic>{'code': 'not_found'});
    }
  });

  bool get asked => api.calls.contains('POST /me/deletion');
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    ),
    'Motdepasse-2026',
  );
  await tester.tap(find.text('Confirmer'));
  await tester.pumpAndSettle();
}

final Finder _delete = find.widgetWithText(
  FilledButton,
  'Supprimer mon compte',
);

void main() {
  testWidgets('employé : effets annoncés, mot de passe, puis déconnexion', (
    WidgetTester tester,
  ) async {
    // L'accueil public est animé sans fin.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final _Server server = _Server();
    await openApp(
      tester,
      server.api,
      AppRoutes.deleteAccountPath,
      permissions: <String>{},
    );
    expect(find.textContaining('restent chez Atelier'), findsOneWidget);
    await tester.tap(_delete);
    await tester.pumpAndSettle();
    expect(server.asked, isFalse); // rien sans le mot de passe

    server.wrongPassword = true;
    await _confirm(tester);
    expect(server.asked, isFalse);

    server.wrongPassword = false;
    await _confirm(tester);
    expect(server.asked, isTrue);
    expect(server.api.tokens.value, isNull);
    expect(find.text('Votre compte est supprimé.'), findsOneWidget);
    expect(_delete, findsNothing);
  });

  testWidgets('seul propriétaire : suppression prévue, puis annulée', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(owner: true);
    await openApp(
      tester,
      server.api,
      AppRoutes.deleteAccountPath,
      permissions: <String>{},
    );
    expect(find.textContaining('Cela concerne 12 personnes.'), findsOneWidget);
    expect(find.textContaining('ses factures sont gardés'), findsOneWidget);
    await tester.tap(find.text('Programmer la suppression'));
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(find.text('Suppression prévue'), findsOneWidget);
    expect(find.textContaining('25 janvier 2027'), findsOneWidget);
    expect(server.api.tokens.value, isNotNull); // toujours connecté

    await tester.tap(find.text('Annuler la suppression'));
    await tester.pumpAndSettle();
    expect(server.plannedAt, isNull);
    expect(find.text('Programmer la suppression'), findsOneWidget);
  });

  testWidgets('les effets ont changé depuis : rien n\'est supprimé', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server(owner: true);
    await openApp(
      tester,
      server.api,
      AppRoutes.deleteAccountPath,
      permissions: <String>{},
    );
    await tester.tap(find.text('Programmer la suppression'));
    await tester.pumpAndSettle();
    server.owner = false; // un autre propriétaire vient d'être nommé
    await _confirm(tester);
    expect(server.asked, isFalse);
    expect(find.textContaining('viennent de changer'), findsOneWidget);
    expect(_delete, findsOneWidget);
  });

  testWidgets('accueil : chacun est prévenu, seul le demandeur annule', (
    WidgetTester tester,
  ) async {
    for (final bool mine in <bool>[true, false]) {
      await openApp(
        tester,
        _Server().api,
        AppRoutes.homePath,
        permissions: <String>{},
        deletion: (at: DateTime(2027, 1, 25), mine: mine),
      );
      expect(
        find.textContaining("L'entreprise Atelier sera supprimée"),
        findsOneWidget,
      );
      expect(
        find.text('Annuler la suppression'),
        mine ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Exporter mes données'),
        mine ? findsNothing : findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('ouverte malgré un abonnement terminé ou une protection exigée', () {
    const AppSession unpaid = AppSession(
      userId: 'u',
      displayName: 'A',
      firstName: 'A',
      permissions: <String>{'subscriptions.manage'},
      billingRestricted: true,
    );
    const AppSession unprotected = AppSession(
      userId: 'u',
      displayName: 'A',
      firstName: 'A',
      mfa: MfaStatus(setupRequired: true),
    );
    for (final AppSession s in <AppSession>[unpaid, unprotected]) {
      expect(sessionGuard(AppRoutes.deleteAccountPath, s), isNull);
      expect(sessionGuard(AppRoutes.termsPath, s), isNull);
    }
    expect(sessionGuard(AppRoutes.profilePath, unpaid), isNotNull);
    expect(
      sessionGuard(AppRoutes.deleteAccountPath, null),
      AppRoutes.loginPath,
    );
  });

  test('la suppression prévue est lue dans le profil', () {
    final AppSession session = sessionFromJson(<String, dynamic>{
      'user': <String, dynamic>{'id': 'u', 'email': 'a@demo.test'},
      'company': <String, dynamic>{'id': 'c', 'displayName': 'Atelier'},
      'permissions': <String>[],
      'subscriptionActive': true,
      'deletion': <String, dynamic>{
        'at': '2027-01-25T12:00:00.000Z',
        'mine': false,
      },
    });
    expect(session.deletion?.mine, isFalse);
    expect(session.copyWith(emailVerified: true).deletion, isNotNull);
    expect(session.copyWith(deletion: () => null).deletion, isNull);
  });
}
