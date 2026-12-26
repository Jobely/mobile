import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/features/companies/presentation/pages/create_company_page.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:flutter/material.dart';

import '../../helpers/fakes_lot1.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets("exige toutes les informations avant de continuer", (
    WidgetTester tester,
  ) async {
    final FakeCompanyRepository repo = FakeCompanyRepository();
    await pumpApp(
      tester,
      const CreateCompanyPage(),
      overrides: [companyRepositoryProvider.overrideWithValue(repo)],
    );

    expect(find.text('Étape 1 sur 3'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Continuer'));
    await tester.pumpAndSettle();

    expect(find.text('Ce champ est obligatoire.'), findsNWidgets(7));
    expect(repo.created, isNull);
  });

  testWidgets('aucun pays proposé ; la devise suit le pays choisi', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const CreateCompanyPage(),
      overrides: [
        companyRepositoryProvider.overrideWithValue(FakeCompanyRepository()),
      ],
    );
    Future<void> choose(String field, String country) async {
      await tester.ensureVisible(find.text(field));
      await tester.tap(find.text(field), warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.tap(find.text(country).last);
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('Devise :'), findsNothing);
    expect(find.text('Africa/Lome'), findsNothing);

    await choose('Choisissez un pays', 'Togo');
    expect(find.textContaining('Devise : F CFA (XOF).'), findsOneWidget);
    expect(find.text('Africa/Lome'), findsOneWidget);

    await choose('Togo', 'Allemagne');
    expect(find.textContaining('Devise : € (EUR).'), findsOneWidget);
    expect(find.text('Europe/Berlin'), findsOneWidget);
  });

  testWidgets('les textes à accepter sont cités, avec leurs liens', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const CreateCompanyPage(),
      overrides: [
        companyRepositoryProvider.overrideWithValue(FakeCompanyRepository()),
      ],
    );
    expect(find.textContaining('vous acceptez les conditions'), findsOneWidget);
    expect(find.text("Conditions d'utilisation"), findsOneWidget);
    expect(find.text('Politique de confidentialité'), findsOneWidget);
  });

  testWidgets("affiche l'erreur quand le service n'est pas configuré", (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, const CreateCompanyPage());

    expect(
      find.text("Ce service n'est pas encore disponible."),
      findsOneWidget,
    );
  });
}
