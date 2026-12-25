import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

abstract interface class LeaveRepository {
  /// Soldes et mouvements ; sans [employeeId], ceux de l'utilisateur connecté.
  Future<LeaveAccount> loadAccount({String? employeeId});

  Future<void> adjustBalance(LeaveAdjustment adjustment);

  Future<LeaveSettings> loadSettings();

  Future<void> saveWorkingDays(List<int> days);

  Future<void> createType(LeaveTypeRules rules);

  Future<void> updateType(LeaveTypeRules before, LeaveTypeRules after);

  Future<List<Holiday>> loadHolidays(int year);

  Future<void> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  });

  Future<void> removeHoliday(String id);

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
