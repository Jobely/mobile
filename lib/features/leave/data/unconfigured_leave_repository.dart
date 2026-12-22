import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';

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
}
