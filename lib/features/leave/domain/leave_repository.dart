import 'package:jobely/features/leave/domain/leave_models.dart';

abstract interface class LeaveRepository {
  Future<LeaveOverview> loadOverview();

  Future<List<LeaveType>> loadTypes();

  Future<LeavePreview> preview(LeaveRequestDraft draft);

  Future<void> submit(LeaveRequestDraft draft);

  /// Demandes en attente pour le valideur connecté.
  Future<List<LeaveApproval>> loadApprovals();

  /// Un refus exige une justification visible par le collaborateur.
  Future<void> decide({
    required String requestId,
    required bool approve,
    String? reason,
  });
}
