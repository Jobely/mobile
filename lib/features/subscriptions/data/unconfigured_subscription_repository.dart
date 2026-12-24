import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';

/// Implémentation temporaire : échoue explicitement, ne simule jamais un paiement.
class UnconfiguredSubscriptionRepository implements SubscriptionRepository {
  const UnconfiguredSubscriptionRepository();

  static const AppFailure _failure = AppFailure(AppFailureType.notConfigured);

  @override
  Future<PlanCatalog> loadPlans() => Future<PlanCatalog>.error(_failure);

  @override
  Future<TrialInfo> startTrial() => Future<TrialInfo>.error(_failure);

  @override
  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  }) => Future<CheckoutQuote>.error(_failure);

  @override
  Future<CheckoutQuote> prepareRenewal() =>
      Future<CheckoutQuote>.error(_failure);

  @override
  Future<PaymentReceipt> pay(PaymentRequest request) =>
      Future<PaymentReceipt>.error(_failure);

  @override
  void stopWaiting() {}

  @override
  Future<void> applyChange(CheckoutQuote quote) => Future<void>.error(_failure);
}
