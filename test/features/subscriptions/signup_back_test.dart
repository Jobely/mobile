import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_failed_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_method_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/plan_selection_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/trial_activated_page.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fakes_lot1.dart';

const String _question = 'Choisir votre formule plus tard ?';

/// Abonnement déjà payé : aucun essai en cours.
class _Subscribed extends FakeSubscriptionRepository {
  @override
  Future<PlanCatalog> loadPlans() async => const PlanCatalog(
    plans: <SubscriptionPlan>[FakeSubscriptionRepository.starter],
  );
}

class _Declined extends FakeSubscriptionRepository {
  @override
  Future<PaymentReceipt> pay(PaymentRequest request) async =>
      throw const AppFailure(AppFailureType.paymentDeclined);
}

void main() {
  Future<void> open(
    WidgetTester tester, {
    FakeSubscriptionRepository? repository,
  }) => openApp(
    tester,
    null,
    AppRoutes.plansPath,
    permissions: <String>{AppPermissions.subscriptionsManage},
    overrides: [
      subscriptionRepositoryProvider.overrideWithValue(
        repository ?? FakeSubscriptionRepository(),
      ),
    ],
  );

  /// Bouton ou geste « retour » du téléphone. Retourne `false` si
  /// l'application se fermerait.
  Future<bool> systemBack(WidgetTester tester) async {
    final bool handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    return handled;
  }

  String location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).state.uri.path;

  for (final bool system in <bool>[false, true]) {
    final String how = system ? 'retour du téléphone' : 'flèche de retour';

    testWidgets('$how au choix de la formule : on reste, puis on choisit '
        "l'essai", (WidgetTester tester) async {
      await open(tester);
      Future<void> back() async {
        if (system) {
          expect(await systemBack(tester), isTrue);
        } else {
          await tester.tap(find.text('Retour'));
          await tester.pumpAndSettle();
        }
      }

      await back();
      expect(find.text(_question), findsOneWidget);
      expect(find.textContaining('7 jours'), findsWidgets);
      await tester.tap(find.text('Rester ici'));
      await tester.pumpAndSettle();
      expect(find.byType(PlanSelectionPage), findsOneWidget);
      expect(find.text(_question), findsNothing);

      await back();
      await tester.tap(find.text("Continuer avec l'essai"));
      await tester.pumpAndSettle();
      expect(find.byType(TrialActivatedPage), findsOneWidget);
    });
  }

  testWidgets("retour depuis l'essai activé : les formules, pas la sortie", (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.tap(find.textContaining('Essayer gratuitement'));
    await tester.pumpAndSettle();
    expect(find.byType(TrialActivatedPage), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(find.byType(PlanSelectionPage), findsOneWidget);
  });

  testWidgets('retour depuis le moyen de paiement : les formules, sans '
      'question', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentMethodPage), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(find.byType(PlanSelectionPage), findsOneWidget);
    expect(find.text(_question), findsNothing);
  });

  testWidgets('paiement refusé : retour au moyen de paiement, puis aux '
      'formules', (WidgetTester tester) async {
    await open(tester, repository: _Declined());
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PayPal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentFailedPage), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(find.byType(PaymentMethodPage), findsOneWidget);
    expect(await systemBack(tester), isTrue);
    expect(find.byType(PlanSelectionPage), findsOneWidget);
  });

  testWidgets("entreprise déjà abonnée : retour à l'accueil sans question", (
    WidgetTester tester,
  ) async {
    await open(tester, repository: _Subscribed());
    expect(await systemBack(tester), isTrue);
    expect(find.text(_question), findsNothing);
    expect(location(tester), AppRoutes.homePath);
  });
}
