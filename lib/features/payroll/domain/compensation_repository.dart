import 'package:jobely/features/payroll/domain/compensation.dart';

/// Rémunérations. Toute écriture peut exiger le mot de passe
/// (`AppFailureType.stepUpRequired`).
abstract interface class CompensationRepository {
  Future<List<MemberPay>> loadMembers();

  /// Consultation journalisée par le serveur.
  Future<MemberCompensation> load(String employeeId);

  Future<void> add(String employeeId, CompensationDraft draft);

  Future<void> change(
    String employeeId,
    String compensationId, {
    required String amount,
    required DateTime effectiveFrom,
    String? reason,
  });

  /// [endedOn] : dernier jour compris ; `null` : saisie par erreur.
  Future<void> end(String employeeId, String compensationId, DateTime? endedOn);
}
