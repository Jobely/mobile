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

  test("refuse une heure de fin antérieure ou égale au début", () {
    expect(
      _draft(const LocalTime(17, 0), const LocalTime(9, 0)).validate(),
      <TimesheetIssue>[TimesheetIssue.endBeforeStart],
    );
    expect(
      _draft(const LocalTime(9, 0), const LocalTime(9, 0)).validate(),
      <TimesheetIssue>[TimesheetIssue.endBeforeStart],
    );
  });

  test('refuse une pause plus longue que la durée travaillée', () {
    expect(
      _draft(const LocalTime(9, 0), const LocalTime(10, 0), 90).validate(),
      <TimesheetIssue>[TimesheetIssue.breakTooLong],
    );
  });
}
