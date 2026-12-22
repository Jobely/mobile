import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/subscriptions/presentation/pages/plan_selection_page.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

import '../../helpers/fakes_lot1.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche les formules du catalogue et la recommandation', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const PlanSelectionPage(),
      locale: const Locale('en'),
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(
          FakeSubscriptionRepository(),
        ),
      ],
    );

    expect(find.text('Starter'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('7-day free trial, no commitment.'), findsOneWidget);
    expect(find.textContaining('Try free for 7 days'), findsOneWidget);
  });

  testWidgets('bascule vers la facturation annuelle', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const PlanSelectionPage(),
      locale: const Locale('en'),
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(
          FakeSubscriptionRepository(),
        ),
      ],
    );

    await tester.tap(find.text('Annual'));
    await tester.pumpAndSettle();

    expect(find.text('Annual billing: 17% savings.'), findsOneWidget);
    expect(find.textContaining('/ year'), findsWidgets);
  });

  testWidgets('affiche une erreur traduite si le catalogue échoue', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const PlanSelectionPage(),
      locale: const Locale('en'),
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(
          FakeSubscriptionRepository(
            failure: const AppFailure(AppFailureType.network),
          ),
        ),
      ],
    );

    expect(
      find.text('Unable to connect. Check your network and try again.'),
      findsOneWidget,
    );
  });
}
