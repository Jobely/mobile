import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/errors/app_failure.dart';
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
  DateTime build() => _monday(DateTime.now());

  /// Jours calendaires : ajouter 24 h se tromperait aux changements d'heure.
  static DateTime _monday(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  void previous() => state = DateTime(state.year, state.month, state.day - 7);

  void next() => state = DateTime(state.year, state.month, state.day + 7);

  void show(DateTime day) => state = _monday(day);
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

final FutureProviderFamily<TimesheetDetails, String> timesheetEntryProvider =
    FutureProvider.autoDispose.family<TimesheetDetails, String>(
      (Ref ref, String entryId) =>
          ref.read(attendanceRepositoryProvider).loadEntry(entryId),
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
    if (entry != null) _refresh(entry.date);
    return entry != null;
  }

  Future<bool> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  }) => _change(
    entry,
    draft.date,
    (AttendanceRepository r) => r.correct(entry, draft, reason: reason),
  );

  Future<bool> cancel(TimesheetEntry entry, String reason) => _change(
    entry,
    entry.date,
    (AttendanceRepository r) => r.cancel(entry, reason: reason),
  );

  Future<bool> _change(
    TimesheetEntry entry,
    DateTime day,
    Future<void> Function(AttendanceRepository) action,
  ) async {
    final bool? ok = await run<bool>(() async {
      await action(ref.read(attendanceRepositoryProvider));
      return true;
    });
    final bool done = ok ?? false;
    // Recharger sur un simple échec réseau effacerait la saisie en cours.
    if (done || _outdated.contains(_failureType)) {
      ref.invalidate(timesheetEntryProvider(entry.id));
    }
    if (done) _refresh(day);
    return done;
  }

  /// Refus qui prouvent que la déclaration affichée n'est plus à jour.
  static const Set<AppFailureType> _outdated = <AppFailureType>{
    AppFailureType.hoursChanged,
    AppFailureType.hoursNotEditable,
    AppFailureType.hoursPeriodClosed,
  };

  AppFailureType? get _failureType {
    final Object? error = state.error;
    return error is AppFailure ? error.type : null;
  }

  /// Montre la semaine concernée, à jour.
  void _refresh(DateTime day) {
    ref.read(weekCursorProvider.notifier).show(day);
    ref.invalidate(weekHoursProvider);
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
