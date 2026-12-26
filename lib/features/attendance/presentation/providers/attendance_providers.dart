import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/attendance/data/unconfigured_attendance_repository.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';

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

/// Change après chaque opération : tout écran d'heures se met à jour.
class HoursRevision extends Notifier<int> {
  @override
  int build() {
    // Les noms fournis par Jobely changent avec la langue du téléphone.
    ref.listen(appLanguageProvider, (_, _) => bump());
    return 0;
  }

  void bump() => state++;
}

final NotifierProvider<HoursRevision, int> hoursRevisionProvider =
    NotifierProvider<HoursRevision, int>(HoursRevision.new);

/// Semaine de l'utilisateur (`null`) ou d'un collaborateur.
final FutureProviderFamily<WeekHours, String?> weekHoursProvider =
    FutureProvider.autoDispose.family<WeekHours, String?>((
      Ref ref,
      String? employeeId,
    ) {
      ref.watch(hoursRevisionProvider);
      return ref
          .read(attendanceRepositoryProvider)
          .loadWeek(ref.watch(weekCursorProvider), employeeId: employeeId);
    }, retry: noRetry);

final FutureProviderFamily<TimesheetDetails, String> timesheetEntryProvider =
    FutureProvider.autoDispose.family<TimesheetDetails, String>((
      Ref ref,
      String entryId,
    ) {
      ref.watch(hoursRevisionProvider);
      return ref.read(attendanceRepositoryProvider).loadEntry(entryId);
    }, retry: noRetry);

final FutureProvider<HoursTodo> hoursTodoProvider =
    FutureProvider.autoDispose<HoursTodo>((Ref ref) {
      ref.watch(hoursRevisionProvider);
      return ref.read(attendanceRepositoryProvider).loadTodo();
    }, retry: noRetry);

/// Catégories proposées dans le formulaire d'heures.
final FutureProvider<List<WorkCategory>> workCategoriesProvider =
    FutureProvider.autoDispose<List<WorkCategory>>((Ref ref) {
      ref.watch(appLanguageProvider);
      return ref.read(attendanceRepositoryProvider).loadCategories();
    }, retry: noRetry);

/// Toutes les catégories, pour le propriétaire et les RH.
final FutureProvider<List<WorkCategory>> allWorkCategoriesProvider =
    FutureProvider.autoDispose<List<WorkCategory>>((Ref ref) {
      ref.watch(appLanguageProvider);
      return ref.read(attendanceRepositoryProvider).loadAllCategories();
    }, retry: noRetry);

class WorkCategoryController extends AsyncActionNotifier {
  /// [before] est `null` pour une création.
  Future<bool> save(
    WorkCategory? before, {
    required String name,
    required bool isActive,
  }) async {
    final AttendanceRepository repository = ref.read(
      attendanceRepositoryProvider,
    );
    final bool ok =
        await run<bool>(() async {
          if (before == null) {
            await repository.createCategory(name);
          } else {
            await repository.updateCategory(
              before,
              WorkCategory(id: before.id, name: name, isActive: isActive),
            );
          }
          return true;
        }) ??
        false;
    if (ok) {
      ref
        ..invalidate(allWorkCategoriesProvider)
        ..invalidate(workCategoriesProvider);
    }
    return ok;
  }
}

final AsyncNotifierProvider<WorkCategoryController, void>
workCategoryControllerProvider =
    AsyncNotifierProvider.autoDispose<WorkCategoryController, void>(
      WorkCategoryController.new,
    );

/// Premier jour du mois à clôturer (par défaut : le mois précédent).
class MonthCursor extends Notifier<DateTime> {
  @override
  DateTime build() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month - 1);
  }

  void previous() => state = DateTime(state.year, state.month - 1);

  void next() => state = DateTime(state.year, state.month + 1);

  void show(DateTime month) => state = DateTime(month.year, month.month);
}

final NotifierProvider<MonthCursor, DateTime> monthCursorProvider =
    NotifierProvider.autoDispose<MonthCursor, DateTime>(MonthCursor.new);

final FutureProvider<MonthSummary> monthSummaryProvider =
    FutureProvider.autoDispose<MonthSummary>((Ref ref) {
      ref.watch(hoursRevisionProvider);
      return ref
          .read(attendanceRepositoryProvider)
          .loadMonth(ref.watch(monthCursorProvider));
    }, retry: noRetry);

/// Heures d'un collaborateur sur le mois à clôturer.
final FutureProviderFamily<WeekHours, String> memberMonthProvider =
    FutureProvider.autoDispose.family<WeekHours, String>((
      Ref ref,
      String employeeId,
    ) {
      ref.watch(hoursRevisionProvider);
      return ref
          .read(attendanceRepositoryProvider)
          .loadMemberMonth(ref.watch(monthCursorProvider), employeeId);
    }, retry: noRetry);

/// Toutes les opérations sur les heures : déclarer, corriger, contrôler,
/// clôturer.
class HoursController extends AsyncActionNotifier {
  Future<bool> submit(TimesheetDraft draft, {OnBehalf? onBehalf}) => _do(
    (AttendanceRepository r) => r.submit(draft, onBehalf: onBehalf),
    show: draft.date,
  );

  Future<bool> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  }) => _do(
    (AttendanceRepository r) => r.correct(entry, draft, reason: reason),
    show: draft.date,
  );

  Future<bool> cancel(TimesheetEntry entry, String reason) =>
      _do((AttendanceRepository r) => r.cancel(entry, reason: reason));

  Future<bool> maintain(TimesheetEntry entry, String reason) =>
      _do((AttendanceRepository r) => r.maintain(entry, reason: reason));

  Future<bool> confirm(TimesheetEntry entry) =>
      _do((AttendanceRepository r) => r.confirm(entry));

  Future<bool> sendBack(
    TimesheetEntry entry,
    SendBackKind kind,
    String reason,
  ) => _do(
    (AttendanceRepository r) => r.sendBack(entry, kind: kind, reason: reason),
  );

  Future<bool> closeMonth(DateTime month) =>
      _do((AttendanceRepository r) => r.closeMonth(month));

  Future<bool> reopenMonth(DateTime month, String reason) =>
      _do((AttendanceRepository r) => r.reopenMonth(month, reason: reason));

  /// [show] : semaine à afficher après l'opération.
  Future<bool> _do(
    Future<void> Function(AttendanceRepository) action, {
    DateTime? show,
  }) async {
    final bool done =
        await run<bool>(() async {
          await action(ref.read(attendanceRepositoryProvider));
          return true;
        }) ??
        false;
    if (done && show != null) ref.read(weekCursorProvider.notifier).show(show);
    // Recharger sur un simple échec réseau effacerait la saisie en cours.
    if (done || _outdated.contains(_failureType)) {
      ref.read(hoursRevisionProvider.notifier).bump();
    }
    // Désactivée pendant la saisie : relire la liste, sans perdre le reste.
    if (_failureType == AppFailureType.workCategoryNotOffered) {
      ref.invalidate(workCategoriesProvider);
    }
    return done;
  }

  /// Refus qui prouvent que l'écran affiché n'est plus à jour.
  static const Set<AppFailureType> _outdated = <AppFailureType>{
    AppFailureType.hoursChanged,
    AppFailureType.hoursNotEditable,
    AppFailureType.hoursPeriodClosed,
    AppFailureType.monthPending,
    AppFailureType.monthNotClosed,
  };

  AppFailureType? get _failureType {
    final Object? error = state.error;
    return error is AppFailure ? error.type : null;
  }
}

final AsyncNotifierProvider<HoursController, void> hoursControllerProvider =
    AsyncNotifierProvider.autoDispose<HoursController, void>(
      HoursController.new,
    );
