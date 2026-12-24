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

    expect(find.text('Ce champ est obligatoire.'), findsNWidgets(6));
    expect(repo.created, isNull);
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
