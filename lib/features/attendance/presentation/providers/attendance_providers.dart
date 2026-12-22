import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/attendance/data/unconfigured_attendance_repository.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';

final Provider<AttendanceRepository> attendanceRepositoryProvider =
    Provider<AttendanceRepository>(
      (Ref ref) => const UnconfiguredAttendanceRepository(),
    );

/// Lundi de la semaine consultée (par défaut : semaine en cours).
class WeekCursor extends Notifier<DateTime> {
  @override
  DateTime build() {
    final DateTime now = DateTime.now();
    final DateTime day = DateTime(now.year, now.month, now.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  void previous() => state = state.subtract(const Duration(days: 7));

  void next() => state = state.add(const Duration(days: 7));
}

final NotifierProvider<WeekCursor, DateTime> weekCursorProvider =
    NotifierProvider<WeekCursor, DateTime>(WeekCursor.new);

final FutureProvider<WeekHours> weekHoursProvider =
    FutureProvider.autoDispose<WeekHours>(
      (Ref ref) => ref
          .read(attendanceRepositoryProvider)
          .loadWeek(ref.watch(weekCursorProvider)),
      retry: noRetry,
    );

final FutureProviderFamily<DisputeDetails, String> disputeProvider =
    FutureProvider.autoDispose.family<DisputeDetails, String>(
      (Ref ref, String entryId) =>
          ref.read(attendanceRepositoryProvider).loadDispute(entryId),
      retry: noRetry,
    );

class SubmitTimesheetController extends AsyncActionNotifier {
  Future<bool> submit(TimesheetDraft draft) async {
    final TimesheetEntry? entry = await run<TimesheetEntry>(
      () => ref.read(attendanceRepositoryProvider).submit(draft),
    );
    if (entry != null) ref.invalidate(weekHoursProvider);
    return entry != null;
  }
}

final AsyncNotifierProvider<SubmitTimesheetController, void>
submitTimesheetControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitTimesheetController, void>(
      SubmitTimesheetController.new,
    );

class RespondDisputeController extends AsyncActionNotifier {
  Future<bool> submit({
    required String entryId,
    required String response,
    TimesheetDraft? correction,
  }) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(attendanceRepositoryProvider)
          .respondToDispute(
            entryId: entryId,
            response: response,
            correction: correction,
          );
      return true;
    });
    if (ok ?? false) ref.invalidate(weekHoursProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<RespondDisputeController, void>
respondDisputeControllerProvider =
    AsyncNotifierProvider.autoDispose<RespondDisputeController, void>(
      RespondDisputeController.new,
    );
