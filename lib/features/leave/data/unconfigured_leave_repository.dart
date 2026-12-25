import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

class UnconfiguredLeaveRepository implements LeaveRepository {
  const UnconfiguredLeaveRepository();

  @override
  Future<LeaveOverview> loadOverview() => notConfigured();

  @override
  Future<List<LeaveType>> loadTypes() => notConfigured();

  @override
  Future<LeavePreview> preview(LeaveRequestDraft draft) => notConfigured();

  @override
  Future<void> submit(LeaveRequestDraft draft) => notConfigured();

  @override
  Future<List<LeaveApproval>> loadApprovals() => notConfigured();

  @override
  Future<void> decide({
    required String requestId,
    required bool approve,
    String? reason,
  }) => notConfigured();

  @override
  Future<LeaveAccount> loadAccount({String? employeeId}) => notConfigured();

  @override
  Future<void> adjustBalance(LeaveAdjustment adjustment) => notConfigured();

  @override
  Future<LeaveSettings> loadSettings() => notConfigured();

  @override
  Future<void> saveWorkingDays(List<int> days) => notConfigured();

  @override
  Future<void> createType(LeaveTypeRules rules) => notConfigured();

  @override
  Future<void> updateType(LeaveTypeRules before, LeaveTypeRules after) =>
      notConfigured();

  @override
  Future<List<Holiday>> loadHolidays(int year) => notConfigured();

  @override
  Future<void> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  }) => notConfigured();

  @override
  Future<void> removeHoliday(String id) => notConfigured();
}
