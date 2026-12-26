import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

/// Signe des heures d'un jour, du moins urgent au plus urgent.
enum HoursMark { confirmed, filled, correction, disputed }

/// Heures d'une semaine, limitée aux jours du mois affiché.
typedef MonthWeek = ({DateTime start, DateTime end, int minutes});

/// Ce que l'on sait d'un jour.
class CalendarDay {
  const CalendarDay({
    required this.date,
    required this.entries,
    required this.leaves,
    required this.holidays,
  });

  final DateTime date;
  final List<TimesheetEntry> entries;

  /// Absences accordées ou en attente ; accordées d'abord.
  final List<LeaveRequest> leaves;
  final List<Holiday> holidays;

  bool get isEmpty => entries.isEmpty && leaves.isEmpty && holidays.isEmpty;

  /// Signe d'une déclaration ; `null` si elle est annulée.
  static HoursMark? markOf(TimesheetEntry e) => e.cancelled
      ? null
      : switch (e.status) {
          TimesheetStatus.submitted ||
          TimesheetStatus.corrected => HoursMark.filled,
          TimesheetStatus.confirmed ||
          TimesheetStatus.closed => HoursMark.confirmed,
          TimesheetStatus.correctionRequested => HoursMark.correction,
          TimesheetStatus.disputed => HoursMark.disputed,
        };

  /// Plusieurs déclarations : la plus urgente l'emporte. Un jour n'est donc
  /// « confirmé » que si toutes ses heures le sont.
  HoursMark? get mark {
    HoursMark? worst;
    for (final TimesheetEntry e in entries) {
      final HoursMark? m = markOf(e);
      if (m != null && (worst == null || m.index > worst.index)) worst = m;
    }
    return worst;
  }
}

/// Mois affiché en semaines entières, du lundi au dimanche.
class MonthCalendar {
  MonthCalendar({
    required DateTime month,
    this.entries = const <TimesheetEntry>[],
    List<LeaveRequest> leaves = const <LeaveRequest>[],
    this.holidays = const <Holiday>[],
  }) : month = DateTime(month.year, month.month),
       leaves =
           leaves
               .where(
                 (LeaveRequest r) =>
                     r.status == LeaveStatus.approved ||
                     r.status == LeaveStatus.pending,
               )
               .toList()
             ..sort(
               (LeaveRequest a, LeaveRequest b) =>
                   _rank(a.status).compareTo(_rank(b.status)),
             );

  final DateTime month;
  final List<TimesheetEntry> entries;
  final List<LeaveRequest> leaves;
  final List<Holiday> holidays;

  static int _rank(LeaveStatus s) => s == LeaveStatus.approved ? 0 : 1;

  static DateTime firstVisible(DateTime month) {
    final DateTime first = DateTime(month.year, month.month);
    return DateTime(first.year, first.month, 2 - first.weekday);
  }

  static DateTime lastVisible(DateTime month) {
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    return DateTime(last.year, last.month, last.day + 7 - last.weekday);
  }

  /// Jours calendaires : ajouter 24 h se tromperait aux changements d'heure.
  List<List<DateTime>> get weeks {
    final DateTime first = firstVisible(month);
    final DateTime last = lastVisible(month);
    return <List<DateTime>>[
      for (
        DateTime monday = first;
        monday.isBefore(last);
        monday = DateTime(monday.year, monday.month, monday.day + 7)
      )
        <DateTime>[
          for (int i = 0; i < 7; i++)
            DateTime(monday.year, monday.month, monday.day + i),
        ],
    ];
  }

  CalendarDay day(DateTime date) => CalendarDay(
    date: date,
    entries: <TimesheetEntry>[
      for (final TimesheetEntry e in entries)
        if (_same(e.date, date)) e,
    ],
    leaves: <LeaveRequest>[
      for (final LeaveRequest r in leaves)
        if (!date.isBefore(r.start) && !date.isAfter(r.end)) r,
    ],
    holidays: <Holiday>[
      for (final Holiday h in holidays)
        if (_same(h.date, date)) h,
    ],
  );

  /// Les jours des mois voisins n'entrent pas dans le total.
  List<MonthWeek> get weekTotals => <MonthWeek>[
    for (final List<DateTime> week in weeks) _total(week),
  ];

  int get totalMinutes =>
      weekTotals.fold<int>(0, (int sum, MonthWeek w) => sum + w.minutes);

  MonthWeek _total(List<DateTime> week) {
    final List<DateTime> days = <DateTime>[
      for (final DateTime d in week)
        if (d.month == month.month) d,
    ];
    return (
      start: days.first,
      end: days.last,
      minutes: entries
          .where(
            (TimesheetEntry e) => days.any((DateTime d) => _same(d, e.date)),
          )
          .fold<int>(0, (int sum, TimesheetEntry e) => sum + e.durationMinutes),
    );
  }

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
