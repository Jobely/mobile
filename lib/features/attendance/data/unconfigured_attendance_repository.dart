import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';

class UnconfiguredAttendanceRepository implements AttendanceRepository {
  const UnconfiguredAttendanceRepository();

  @override
  Future<WeekHours> loadWeek(DateTime weekStart) => notConfigured();

  @override
  Future<TimesheetEntry> submit(TimesheetDraft draft) => notConfigured();

  @override
  Future<TimesheetDetails> loadEntry(String entryId) => notConfigured();

  @override
  Future<void> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  }) => notConfigured();

  @override
  Future<void> cancel(TimesheetEntry entry, {required String reason}) =>
      notConfigured();

  @override
  Future<DisputeDetails> loadDispute(String entryId) => notConfigured();

  @override
  Future<void> respondToDispute({
    required String entryId,
    required String response,
    TimesheetDraft? correction,
  }) => notConfigured();
}
