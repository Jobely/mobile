import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

void main() {
  test('le moyen de paiement exige une formule choisie', () {
    expect(
      checkoutGuard(
        AppRoutes.paymentMethodPath,
        selection: const PlanSelection(),
        trial: null,
        receipt: null,
      ),
      AppRoutes.plansPath,
    );
    expect(
      checkoutGuard(
        AppRoutes.cardPaymentPath,
        selection: const PlanSelection(planId: 'business'),
        trial: null,
        receipt: null,
      ),
      isNull,
    );
  });

  test("l'écran d'abonnement activé exige un reçu", () {
    expect(
      checkoutGuard(
        AppRoutes.subscriptionActivatedPath,
        selection: const PlanSelection(planId: 'business'),
        trial: null,
        receipt: null,
      ),
      AppRoutes.plansPath,
    );
  });
}
