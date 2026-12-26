import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/dev/demo/demo_overrides.dart';
import 'package:jobely/dev/demo/demo_settings.dart';
import 'package:jobely/features/home/presentation/pages/home_page.dart';
import 'package:jobely/features/leave/presentation/pages/team_leave_page.dart';
import 'package:jobely/features/notifications/presentation/pages/notifications_page.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/settle.dart';

void main() {
  testWidgets("l'accueil affiche le prénom et les éléments à traiter", (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(body: HomePage()),
      overrides: demoOverrides(),
    );
    await settleDemo(tester);

    expect(find.text('Bonjour, Amina 👋'), findsOneWidget);
    // À traiter, puis le signe expliqué dans la légende du calendrier.
    expect(find.text('Heures contestées'), findsNWidgets(2));
    expect(find.text('Couleurs et signes du calendrier'), findsOneWidget);
  });

  testWidgets('les congés de l\'équipe se traitent un par un', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(body: TeamLeavePage()),
      overrides: demoOverrides(),
    );
    await settleDemo(tester);

    expect(find.text('Sara Mensah'), findsOneWidget);
    expect(find.text('Paul Adjei'), findsOneWidget);

    final Finder approve = find.widgetWithText(FilledButton, 'Accorder');
    expect(approve, findsNWidgets(2));
    await tester.tap(approve.first);
    await settleDemo(tester);

    // La demande accordée quitte la liste et rejoint les absences à venir.
    expect(approve, findsOneWidget);
    expect(find.text('Sara Mensah'), findsOneWidget);
    expect(find.text('Paul Adjei'), findsOneWidget);
  });

  testWidgets('les notifications affichent un état vide traduit', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(body: NotificationsPage()),
      overrides: <Override>[
        ...demoOverrides(),
        demoSettingsProvider.overrideWith(
          () => _Settings(const DemoSettings(emptyData: true)),
        ),
      ],
    );
    await settleDemo(tester);

    expect(find.text('Aucune notification'), findsOneWidget);
  });

  testWidgets('une panne réseau affiche l\'écran « Connexion impossible »', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(body: NotificationsPage()),
      overrides: <Override>[
        ...demoOverrides(),
        demoSettingsProvider.overrideWith(
          () => _Settings(const DemoSettings(failNetwork: true)),
        ),
      ],
    );
    await settleDemo(tester);

    expect(find.text('Connexion impossible'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}

class _Settings extends DemoSettingsNotifier {
  _Settings(this._initial);

  final DemoSettings _initial;

  @override
  DemoSettings build() => _initial;
}
