import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/subscriptions/data/unconfigured_subscription_repository.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';

/// À surcharger avec l'implémentation réelle (API + prestataire de paiement).
final Provider<SubscriptionRepository> subscriptionRepositoryProvider =
    Provider<SubscriptionRepository>(
      (Ref ref) => const UnconfiguredSubscriptionRepository(),
    );

final FutureProvider<PlanCatalog> planCatalogProvider =
    FutureProvider<PlanCatalog>(
      (Ref ref) => ref.read(subscriptionRepositoryProvider).loadPlans(),
      retry: noRetry,
    );

/// Choix en cours : cycle de facturation et formule confirmée.
class PlanSelection {
  const PlanSelection({this.cycle = BillingCycle.monthly, this.planId});

  final BillingCycle cycle;
  final String? planId;
}

class PlanSelectionNotifier extends Notifier<PlanSelection> {
  @override
  PlanSelection build() => const PlanSelection();

  void selectCycle(BillingCycle cycle) =>
      state = PlanSelection(cycle: cycle, planId: state.planId);

  void selectPlan(String planId) =>
      state = PlanSelection(cycle: state.cycle, planId: planId);
}

final NotifierProvider<PlanSelectionNotifier, PlanSelection>
planSelectionProvider = NotifierProvider<PlanSelectionNotifier, PlanSelection>(
  PlanSelectionNotifier.new,
);

final FutureProvider<CheckoutQuote> checkoutQuoteProvider =
    FutureProvider.autoDispose<CheckoutQuote>((Ref ref) {
      final PlanSelection selection = ref.watch(planSelectionProvider);
      final String? planId = selection.planId;
      if (planId == null) {
        return Future<CheckoutQuote>.error(
          StateError('Aucune formule sélectionnée'),
        );
      }
      return ref
          .read(subscriptionRepositoryProvider)
          .prepareCheckout(planId: planId, cycle: selection.cycle);
    }, retry: noRetry);

class PaymentMethodSelection extends Notifier<PaymentMethodType?> {
  @override
  PaymentMethodType? build() => null;

  void select(PaymentMethodType method) => state = method;
}

final NotifierProvider<PaymentMethodSelection, PaymentMethodType?>
paymentMethodSelectionProvider =
    NotifierProvider<PaymentMethodSelection, PaymentMethodType?>(
      PaymentMethodSelection.new,
    );

/// Paiement en cours / terminé. `null` tant qu'aucun paiement n'a abouti.
class PaymentController extends AsyncNotifier<PaymentReceipt?> {
  @override
  PaymentReceipt? build() => null;

  Future<void> pay(PaymentRequest request) async {
    state = const AsyncLoading<PaymentReceipt?>();
    state = await AsyncValue.guard<PaymentReceipt?>(
      () => ref.read(subscriptionRepositoryProvider).pay(request),
    );
  }

  void reset() => state = const AsyncData<PaymentReceipt?>(null);
}

final AsyncNotifierProvider<PaymentController, PaymentReceipt?>
paymentControllerProvider =
    AsyncNotifierProvider<PaymentController, PaymentReceipt?>(
      PaymentController.new,
    );

/// Essai gratuit : `TrialInfo` une fois activé par le serveur.
class TrialController extends AsyncNotifier<TrialInfo?> {
  @override
  TrialInfo? build() => null;

  Future<bool> start() async {
    state = const AsyncLoading<TrialInfo?>();
    state = await AsyncValue.guard<TrialInfo?>(
      () => ref.read(subscriptionRepositoryProvider).startTrial(),
    );
    return !state.hasError;
  }
}

final AsyncNotifierProvider<TrialController, TrialInfo?>
trialControllerProvider = AsyncNotifierProvider<TrialController, TrialInfo?>(
  TrialController.new,
);
