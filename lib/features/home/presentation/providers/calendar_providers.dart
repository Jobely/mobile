import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/home/domain/month_calendar.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Jour choisi dans le calendrier de l'accueil ; son mois est celui affiché.
class CalendarCursor extends Notifier<DateTime> {
  @override
  DateTime build() => _today;

  static DateTime get _today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void select(DateTime day) => state = day;

  void today() => state = _today;

  void previousMonth() => _show(DateTime(state.year, state.month - 1));

  void nextMonth() => _show(DateTime(state.year, state.month + 1));

  /// Aujourd'hui s'il est dans ce mois, sinon le premier jour.
  void _show(DateTime month) {
    final DateTime today = _today;
    state = today.year == month.year && today.month == month.month
        ? today
        : month;
  }
}

final NotifierProvider<CalendarCursor, DateTime> calendarCursorProvider =
    NotifierProvider.autoDispose<CalendarCursor, DateTime>(CalendarCursor.new);

/// Ses heures sur toutes les semaines visibles du mois (son premier jour).
final FutureProviderFamily<WeekHours, DateTime> calendarHoursProvider =
    FutureProvider.autoDispose.family<WeekHours, DateTime>((
      Ref ref,
      DateTime month,
    ) {
      ref.watch(hoursRevisionProvider);
      return ref
          .read(attendanceRepositoryProvider)
          .loadRange(
            MonthCalendar.firstVisible(month),
            MonthCalendar.lastVisible(month),
          );
    }, retry: noRetry);

/// Relit tout ce que montre l'accueil ; se termine quand les heures sont là.
Future<void> refreshCalendar(WidgetRef ref) async {
  final DateTime day = ref.read(calendarCursorProvider);
  ref.read(hoursRevisionProvider.notifier).bump();
  ref.read(leaveRevisionProvider.notifier).bump();
  ref
    ..invalidate(leaveTypesProvider)
    ..invalidate(holidaysProvider);
  try {
    await ref.read(calendarHoursProvider(DateTime(day.year, day.month)).future);
  } on Object {
    // L'échec s'affiche dans la page, avec un bouton pour réessayer.
  }
}
