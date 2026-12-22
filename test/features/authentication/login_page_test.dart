import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/presentation/pages/login_page.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche les erreurs de validation sur champs vides', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repo = FakeAuthRepository();
    await pumpApp(
      tester,
      const LoginPage(),
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Ce champ est obligatoire.'), findsNWidgets(2));
    expect(repo.signInCalls, 0);
  });

  testWidgets('affiche un message traduit quand la connexion échoue', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repo = FakeAuthRepository(
      failure: const AppFailure(AppFailureType.invalidCredentials),
    );
    await pumpApp(
      tester,
      const LoginPage(),
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'amina@entreprise.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Adresse e-mail ou mot de passe incorrect.'),
      findsOneWidget,
    );
    expect(repo.signInCalls, 1);
  });

  testWidgets(
    'affiche une erreur explicite si le service n\'est pas configuré',
    (WidgetTester tester) async {
      await pumpApp(tester, const LoginPage());

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'amina@entreprise.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ce service n\'est pas encore disponible.'),
        findsOneWidget,
      );
    },
  );
}
