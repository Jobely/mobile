import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';

class UnconfiguredAttendanceRepository implements AttendanceRepository {
  const UnconfiguredAttendanceRepository();

  @override
  Future<WeekHours> loadWeek(DateTime weekStart, {String? employeeId}) =>
      notConfigured();

  @override
  Future<WeekHours> loadRange(
    DateTime from,
    DateTime to, {
    String? employeeId,
  }) => notConfigured();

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

  @override
  Future<List<WorkCategory>> loadCategories() => notConfigured();

  @override
  Future<List<WorkCategory>> loadAllCategories() => notConfigured();

  @override
  Future<void> createCategory(String name) => notConfigured();

  @override
  Future<void> updateCategory(WorkCategory before, WorkCategory after) =>
      notConfigured();

  @override
  Future<MonthSummary> loadMonth(DateTime month) => notConfigured();

  @override
  Future<WeekHours> loadMemberMonth(DateTime month, String employeeId) =>
      notConfigured();

  @override
  Future<void> closeMonth(DateTime month) => notConfigured();

  @override
  Future<void> reopenMonth(DateTime month, {required String reason}) =>
      notConfigured();
}
