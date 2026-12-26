import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/home/domain/month_calendar.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

TimesheetEntry _entry(
  DateTime date,
  TimesheetStatus status, {
  int minutes = 420,
  bool cancelled = false,
}) => TimesheetEntry(
  id: '$date$status',
  date: date,
  start: const LocalTime(8, 0),
  end: const LocalTime(16, 0),
  breakMinutes: 60,
  durationMinutes: cancelled ? 0 : minutes,
  status: status,
  cancelled: cancelled,
);

LeaveRequest _leave(int from, int to, LeaveStatus status) => LeaveRequest(
  id: '$from$status',
  employeeId: 'm1',
  employeeName: 'Awa',
  start: DateTime(2026, 12, from),
  end: DateTime(2026, 12, to),
  days: 1,
  status: status,
);

void main() {
  test('le mois est affiché en semaines entières, du lundi au dimanche', () {
    final MonthCalendar december = MonthCalendar(month: DateTime(2026, 12, 25));
    expect(december.weeks.first.first, DateTime(2026, 11, 30));
    expect(december.weeks.last.last, DateTime(2027, 1, 3));
    expect(december.weeks, hasLength(5));
    // Février 2027 commence un lundi et finit un dimanche ; octobre 2026 passe
    // à l'heure d'hiver.
    expect(MonthCalendar(month: DateTime(2027, 2)).weeks, hasLength(4));
    for (int m = 1; m <= 24; m++) {
      final List<DateTime> days = MonthCalendar(month: DateTime(2026, m)).weeks
          .expand((List<DateTime> w) => w)
          .toList();
      expect(days.toSet(), hasLength(days.length));
      expect(days.every((DateTime d) => d.hour == 0), isTrue);
      expect(days.length, lessThanOrEqualTo(42));
      expect(days.last.weekday, DateTime.sunday);
    }
  });

  test('le signe le plus urgent du jour l\'emporte', () {
    final DateTime d = DateTime(2026, 12, 10);
    HoursMark? mark(List<TimesheetStatus> statuses) => MonthCalendar(
      month: d,
      entries: <TimesheetEntry>[
        for (final TimesheetStatus s in statuses) _entry(d, s),
      ],
    ).day(d).mark;

    expect(mark(<TimesheetStatus>[]), isNull);
    expect(
      mark(<TimesheetStatus>[TimesheetStatus.submitted]),
      HoursMark.filled,
    );
    expect(
      mark(<TimesheetStatus>[TimesheetStatus.corrected]),
      HoursMark.filled,
    );
    expect(
      mark(<TimesheetStatus>[TimesheetStatus.confirmed]),
      HoursMark.confirmed,
    );
    expect(
      mark(<TimesheetStatus>[TimesheetStatus.closed]),
      HoursMark.confirmed,
    );
    expect(
      mark(<TimesheetStatus>[
        TimesheetStatus.confirmed,
        TimesheetStatus.submitted,
      ]),
      HoursMark.filled,
    );
    expect(
      mark(<TimesheetStatus>[
        TimesheetStatus.disputed,
        TimesheetStatus.correctionRequested,
        TimesheetStatus.confirmed,
      ]),
      HoursMark.disputed,
    );
    expect(
      MonthCalendar(
        month: d,
        entries: <TimesheetEntry>[
          _entry(d, TimesheetStatus.submitted, cancelled: true),
        ],
      ).day(d).mark,
      isNull,
    );
  });

  test('les totaux par semaine s\'arrêtent aux bords du mois', () {
    final MonthCalendar c = MonthCalendar(
      month: DateTime(2026, 12),
      entries: <TimesheetEntry>[
        _entry(DateTime(2026, 11, 30), TimesheetStatus.confirmed),
        _entry(DateTime(2026, 12), TimesheetStatus.confirmed),
        _entry(DateTime(2026, 12, 6), TimesheetStatus.submitted, minutes: 60),
        _entry(DateTime(2026, 12, 31), TimesheetStatus.disputed, minutes: 90),
        _entry(DateTime(2027), TimesheetStatus.submitted),
      ],
    );
    expect(
      c.weekTotals.map((MonthWeek w) => (w.start.day, w.end.day, w.minutes)),
      <(int, int, int)>[
        (1, 6, 480),
        (7, 13, 0),
        (14, 20, 0),
        (21, 27, 0),
        (28, 31, 90),
      ],
    );
    expect(c.totalMinutes, 570);
  });

  test('seules les absences accordées ou en attente sont montrées', () {
    final MonthCalendar c = MonthCalendar(
      month: DateTime(2026, 12),
      leaves: <LeaveRequest>[
        _leave(8, 10, LeaveStatus.pending),
        _leave(10, 11, LeaveStatus.approved),
        _leave(10, 10, LeaveStatus.rejected),
        _leave(10, 10, LeaveStatus.cancelled),
        _leave(10, 10, LeaveStatus.withdrawn),
      ],
    );
    expect(
      c.day(DateTime(2026, 12, 10)).leaves.map((LeaveRequest r) => r.status),
      <LeaveStatus>[LeaveStatus.approved, LeaveStatus.pending],
    );
    expect(c.day(DateTime(2026, 12, 7)).isEmpty, isTrue);
    expect(c.day(DateTime(2026, 12, 12)).isEmpty, isTrue);
  });

  test('on déclare jusqu\'à 31 jours en arrière, jamais en avance', () {
    final DateTime now = DateTime(2026, 12, 25, 9);
    bool can(DateTime d) => TimesheetDraft.canDeclareOn(d, now: now);
    expect(can(DateTime(2026, 12, 25, 23)), isTrue);
    expect(can(DateTime(2026, 12, 26)), isFalse);
    expect(can(DateTime(2026, 11, 24)), isTrue);
    expect(can(DateTime(2026, 11, 23)), isFalse);
  });
}
