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

  /// Devis de la période suivante, à la suite de celle en cours.
  Future<CheckoutQuote> prepareRenewal();

  /// Se termine quand le serveur a confirmé (ou refusé) le paiement.
  Future<PaymentReceipt> pay(PaymentRequest request);

  /// Cesse d'attendre un paiement ; s'il aboutit quand même, le serveur active
  /// l'abonnement.
  void stopWaiting();

  /// Enregistre un changement sans paiement (`scheduled` ou `keep`).
  Future<void> applyChange(CheckoutQuote quote);
}
