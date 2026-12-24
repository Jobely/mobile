import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/domain/billing_repository.dart';

class UnconfiguredBillingAdminRepository implements BillingAdminRepository {
  const UnconfiguredBillingAdminRepository();

  @override
  Future<SubscriptionOverview> loadSubscription() => notConfigured();

  @override
  Future<void> cancelSubscription() => notConfigured();

  @override
  Future<void> resumeSubscription() => notConfigured();

  @override
  Future<BillingRestriction> loadRestriction() => notConfigured();

  @override
  Future<void> requestCompanyDataExport() => notConfigured();
}
