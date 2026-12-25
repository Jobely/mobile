import 'package:jobely/features/payroll/domain/contribution.dart';

/// Cotisations créées par l'entreprise : Jobely ne fournit aucun taux. Toute
/// écriture peut exiger le mot de passe (`AppFailureType.stepUpRequired`).
abstract interface class ContributionRepository {
  Future<Contributions> load();
  Future<void> create(ContributionDraft draft);
  Future<void> change(String id, ContributionDraft draft);

  /// [from] : premier mois où elle ne s'applique plus.
  Future<void> end(String id, DateTime from);
}
