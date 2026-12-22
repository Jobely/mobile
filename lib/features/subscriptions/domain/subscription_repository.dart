import 'package:jobely/features/subscriptions/domain/subscription_models.dart';

/// Abonnements : le serveur reste l'autorité (prix, droits, paiement).
/// Les échecs lèvent une `AppFailure` (ex. `paymentDeclined`).
abstract interface class SubscriptionRepository {
  Future<PlanCatalog> loadPlans();

  Future<TrialInfo> startTrial();

  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  });

  Future<PaymentReceipt> pay(PaymentRequest request);
}
