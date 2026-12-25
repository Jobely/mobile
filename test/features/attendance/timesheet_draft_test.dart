import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';

TimesheetDraft _draft(LocalTime start, LocalTime end, [int pause = 0]) =>
    TimesheetDraft(
      date: DateTime(2026, 12, 21),
      start: start,
      end: end,
      breakMinutes: pause,
    );

void main() {
  test('accepte une déclaration cohérente et estime la durée', () {
    final TimesheetDraft d = _draft(
      const LocalTime(9, 0),
      const LocalTime(17, 30),
      60,
    );
    expect(d.validate(), isEmpty);
    expect(d.estimatedMinutes, 450);
  });

  test('une fin avant le début est celle du lendemain', () {
    final TimesheetDraft d = _draft(
      const LocalTime(22, 0),
      const LocalTime(6, 0),
      30,
    );
    expect(d.endsNextDay, isTrue);
    expect(d.validate(), isEmpty);
    expect(d.estimatedMinutes, 450);
  });

  test('refuse plus de 16 heures, y compris un début égal à la fin', () {
    expect(
      _draft(const LocalTime(8, 0), const LocalTime(0, 0)).validate(),
      isEmpty,
    );
    for (final LocalTime end in const <LocalTime>[
      LocalTime(0, 1),
      LocalTime(8, 0),
    ]) {
      expect(_draft(const LocalTime(8, 0), end).validate(), <TimesheetIssue>[
        TimesheetIssue.tooLong,
      ]);
    }
  });

  test('refuse une pause aussi longue que la plage déclarée', () {
    expect(
      _draft(const LocalTime(9, 0), const LocalTime(10, 0), 60).validate(),
      <TimesheetIssue>[TimesheetIssue.breakTooLong],
    );
  });
}
