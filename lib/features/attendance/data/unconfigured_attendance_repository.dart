import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';

class UnconfiguredAttendanceRepository implements AttendanceRepository {
  const UnconfiguredAttendanceRepository();

  @override
  Future<WeekHours> loadWeek(DateTime weekStart, {String? employeeId}) =>
      notConfigured();

  @override
  Future<TimesheetEntry> submit(TimesheetDraft draft, {OnBehalf? onBehalf}) =>
      notConfigured();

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
  Future<void> maintain(TimesheetEntry entry, {required String reason}) =>
      notConfigured();

  @override
  Future<void> confirm(TimesheetEntry entry) => notConfigured();

  @override
  Future<void> sendBack(
    TimesheetEntry entry, {
    required SendBackKind kind,
    required String reason,
  }) => notConfigured();

  @override
  Future<HoursTodo> loadTodo() => notConfigured();
}
