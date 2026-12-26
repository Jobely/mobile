import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/billing_admin/data/unconfigured_billing_repository.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/domain/billing_repository.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

final Provider<BillingAdminRepository> billingAdminRepositoryProvider =
    Provider<BillingAdminRepository>(
      (Ref ref) => const UnconfiguredBillingAdminRepository(),
    );

final FutureProvider<SubscriptionOverview> subscriptionOverviewProvider =
    FutureProvider.autoDispose<SubscriptionOverview>((Ref ref) {
      ref
        ..watch(sessionKeyProvider)
        ..watch(appLanguageProvider)
        // Un paiement confirmé change la date et la formule.
        ..watch(paymentReceiptProvider);
      return ref.read(billingAdminRepositoryProvider).loadSubscription();
    }, retry: noRetry);

final FutureProvider<BillingRestriction> billingRestrictionProvider =
    FutureProvider.autoDispose<BillingRestriction>(
      (Ref ref) => ref.read(billingAdminRepositoryProvider).loadRestriction(),
      retry: noRetry,
    );

class BillingActionsController extends AsyncActionNotifier {
  Future<bool> setCancelled(bool cancelled) async {
    final bool? ok = await run<bool>(() async {
      final BillingAdminRepository repo = ref.read(
        billingAdminRepositoryProvider,
      );
      await (cancelled ? repo.cancelSubscription() : repo.resumeSubscription());
      return true;
    });
    if (ok ?? false) ref.invalidate(subscriptionOverviewProvider);
    return ok ?? false;
  }

  Future<bool> exportData() async {
    final bool? ok = await run<bool>(() async {
      await ref.read(billingAdminRepositoryProvider).requestCompanyDataExport();
      return true;
    });
    return ok ?? false;
  }
}

final AsyncNotifierProvider<BillingActionsController, void>
billingActionsControllerProvider =
    AsyncNotifierProvider.autoDispose<BillingActionsController, void>(
      BillingActionsController.new,
    );
