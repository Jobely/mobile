import 'package:jobely/features/billing_admin/domain/billing_models.dart';

abstract interface class BillingAdminRepository {
  Future<SubscriptionOverview> loadSubscription();

  /// Résiliation : les données de l'entreprise sont conservées.
  Future<void> cancelSubscription();

  /// Revient sur une résiliation avant la fin de la période payée.
  Future<void> resumeSubscription();

  Future<BillingRestriction> loadRestriction();

  Future<void> requestCompanyDataExport();
}
