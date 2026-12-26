import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/data/unconfigured_subscription_repository.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';

/// À surcharger avec l'implémentation réelle (API + prestataire de paiement).
final Provider<SubscriptionRepository> subscriptionRepositoryProvider =
    Provider<SubscriptionRepository>(
      (Ref ref) => const UnconfiguredSubscriptionRepository(),
    );

final FutureProvider<PlanCatalog> planCatalogProvider =
    FutureProvider<PlanCatalog>((Ref ref) {
      ref
        ..watch(sessionKeyProvider)
        ..watch(appLanguageProvider);
      return ref.read(subscriptionRepositoryProvider).loadPlans();
    }, retry: noRetry);

/// Choix en cours : cycle de facturation et formule confirmée, ou renouvellement.
class PlanSelection {
  const PlanSelection({
    this.cycle = BillingCycle.monthly,
    this.planId,
    this.renewal = false,
  });

  final BillingCycle cycle;
  final String? planId;
  final bool renewal;

  bool get isEmpty => planId == null && !renewal;
}

class PlanSelectionNotifier extends Notifier<PlanSelection> {
  @override
  PlanSelection build() {
    ref.watch(sessionKeyProvider);
    return const PlanSelection();
  }

  void selectCycle(BillingCycle cycle) =>
      state = PlanSelection(cycle: cycle, planId: state.planId);

  void selectPlan(String planId) =>
      state = PlanSelection(cycle: state.cycle, planId: planId);

  void selectRenewal() => state = const PlanSelection(renewal: true);
}

final NotifierProvider<PlanSelectionNotifier, PlanSelection>
planSelectionProvider = NotifierProvider<PlanSelectionNotifier, PlanSelection>(
  PlanSelectionNotifier.new,
);

final FutureProvider<CheckoutQuote> checkoutQuoteProvider =
    FutureProvider.autoDispose<CheckoutQuote>((Ref ref) {
      ref.watch(appLanguageProvider);
      final PlanSelection selection = ref.watch(planSelectionProvider);
      if (selection.renewal) {
        return ref.read(subscriptionRepositoryProvider).prepareRenewal();
      }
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

/// Devis affiché avec la proposition de renouvellement, relu après un paiement.
final FutureProvider<CheckoutQuote> renewalQuoteProvider =
    FutureProvider.autoDispose<CheckoutQuote>((Ref ref) {
      ref
        ..watch(sessionKeyProvider)
        ..watch(appLanguageProvider)
        ..watch(paymentReceiptProvider);
      return ref.read(subscriptionRepositoryProvider).prepareRenewal();
    }, retry: noRetry);

/// Dernier paiement confirmé par le serveur.
final Provider<PaymentReceipt?> paymentReceiptProvider =
    Provider<PaymentReceipt?>(
      (Ref ref) => ref.watch(paymentControllerProvider).value,
    );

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
  PaymentReceipt? build() {
    ref.watch(sessionKeyProvider);
    _attempt++;
    return null;
  }

  PaymentRequest? _request;
  int _attempt = 0;

  /// Page du prestataire ouverte : l'utilisateur peut la rouvrir ou renoncer.
  bool get isHosted => _request?.quote.hostedPage ?? false;

  Future<void> pay(PaymentRequest request) async {
    _request = request;
    final int attempt = ++_attempt;
    state = const AsyncLoading<PaymentReceipt?>();
    final AsyncValue<PaymentReceipt?> result =
        await AsyncValue.guard<PaymentReceipt?>(
          () => ref.read(subscriptionRepositoryProvider).pay(request),
        );
    if (!ref.mounted || attempt != _attempt) return; // remplacé ou abandonné
    if (!result.hasError) await _refreshSession();
    if (!ref.mounted || attempt != _attempt) return;
    state = result;
  }

  Future<void> reopen() async {
    final PaymentRequest? request = _request;
    if (request != null) await pay(request);
  }

  void stopWaiting() {
    ref.read(subscriptionRepositoryProvider).stopWaiting();
    reset();
  }

  void reset() {
    _attempt++;
    state = const AsyncData<PaymentReceipt?>(null);
  }

  /// Le paiement rouvre l'accès : droits et formule sont relus sur le serveur.
  Future<void> _refreshSession() async {
    ref.invalidate(planCatalogProvider);
    try {
      final AppSession? session = await ref
          .read(authRepositoryProvider)
          .restoreSession();
      if (session != null) {
        ref.read(sessionProvider.notifier).signedIn(session);
      }
    } catch (_) {
      // Le paiement est confirmé ; la session sera relue à la prochaine ouverture.
    }
  }
}

final AsyncNotifierProvider<PaymentController, PaymentReceipt?>
paymentControllerProvider =
    AsyncNotifierProvider<PaymentController, PaymentReceipt?>(
      PaymentController.new,
    );

/// Essai gratuit : `TrialInfo` une fois activé par le serveur.
class TrialController extends AsyncNotifier<TrialInfo?> {
  @override
  TrialInfo? build() {
    ref.watch(sessionKeyProvider);
    return null;
  }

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

/// Changement de formule sans paiement immédiat.
class PlanChangeController extends AsyncActionNotifier {
  Future<bool> apply(CheckoutQuote quote) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(subscriptionRepositoryProvider).applyChange(quote);
      return true;
    });
    if (ok ?? false) ref.invalidate(planCatalogProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<PlanChangeController, void>
planChangeControllerProvider =
    AsyncNotifierProvider.autoDispose<PlanChangeController, void>(
      PlanChangeController.new,
    );
