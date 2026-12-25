import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';

class ApiAttendanceRepository implements AttendanceRepository {
  const ApiAttendanceRepository(this._api);

  final ApiClient _api;

  @override
  Future<WeekHours> loadWeek(DateTime weekStart) async {
    final DateTime weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 6,
    );
    final JsonMap json = await _api.get(
      '/time-entries',
      query: <String, String>{'from': _day(weekStart), 'to': _day(weekEnd)},
    );
    return WeekHours(
      weekStart: weekStart,
      weekEnd: weekEnd,
      declaredMinutes: json['declaredMinutes'] as int,
      entries: <TimesheetEntry>[
        for (final JsonMap e in (json['items'] as List<dynamic>).cast())
          _entry(e),
      ],
    );
  }

  @override
  Future<TimesheetEntry> submit(TimesheetDraft draft) async =>
      _entry(await _api.post('/time-entries', _body(draft)));

  @override
  Future<TimesheetDetails> loadEntry(String entryId) async {
    final JsonMap json = await _api.get('/time-entries/$entryId');
    return TimesheetDetails(
      entry: _entry(json),
      history: <TimesheetEvent>[
        for (final JsonMap e in (json['history'] as List<dynamic>).cast())
          _event(e),
      ],
    );
  }

  @override
  Future<void> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  }) => _api.put('/time-entries/${entry.id}', <String, dynamic>{
    ..._body(draft),
    'version': entry.version,
    if (reason != null) 'reason': reason,
  });

  @override
  Future<void> cancel(TimesheetEntry entry, {required String reason}) =>
      _api.post('/time-entries/${entry.id}/cancel', <String, dynamic>{
        'version': entry.version,
        'reason': reason,
      });

  // Contestations : arrivent avec la validation par le responsable.
  @override
  Future<DisputeDetails> loadDispute(String entryId) => notConfigured();

  @override
  Future<void> respondToDispute({
    required String entryId,
    required String response,
    TimesheetDraft? correction,
  }) => notConfigured();

  /// Heures locales, sans durée : le serveur la calcule.
  static JsonMap _body(TimesheetDraft d) => <String, dynamic>{
    'date': _day(d.date),
    'start': _time(d.start),
    'end': _time(d.end),
    'breakMinutes': d.breakMinutes,
    if (d.project != null) 'activity': d.project,
    if (d.comment != null) 'comment': d.comment,
  };

  static TimesheetEntry _entry(JsonMap e) => TimesheetEntry(
    id: e['id'] as String,
    date: DateTime.parse(e['date'] as String),
    start: _parseTime(e['start'] as String),
    end: _parseTime(e['end'] as String),
    endsNextDay: e['endsNextDay'] as bool,
    breakMinutes: e['breakMinutes'] as int,
    durationMinutes: e['durationMinutes'] as int,
    status: switch (e['status']) {
      'submitted' => TimesheetStatus.submitted,
      'confirmed' => TimesheetStatus.confirmed,
      'disputed' => TimesheetStatus.disputed,
      'correction_requested' => TimesheetStatus.correctionRequested,
      'corrected' => TimesheetStatus.corrected,
      'closed' => TimesheetStatus.closed,
      _ => throw const AppFailure(AppFailureType.unknown),
    },
    cancelled: e['cancelled'] as bool,
    version: e['version'] as int,
    editable: e['editable'] as bool,
    onBehalfOf: e['onBehalf'] as bool,
    submittedBy: e['submittedBy'] as String?,
    reason: e['reason'] as String?,
    project: e['activity'] as String?,
    comment: e['comment'] as String?,
  );

  static TimesheetEvent _event(JsonMap e) {
    final JsonMap hours = e['hours'] as JsonMap;
    return TimesheetEvent(
      type: switch (e['type']) {
        'submitted' => TimesheetEventType.submitted,
        'confirmed' => TimesheetEventType.confirmed,
        'disputed' => TimesheetEventType.disputed,
        'correction_requested' => TimesheetEventType.correctionRequested,
        'corrected' => TimesheetEventType.corrected,
        'closed' => TimesheetEventType.closed,
        'reopened' => TimesheetEventType.reopened,
        _ => TimesheetEventType.commented,
      },
      at: DateTime.parse(e['at'] as String).toLocal(),
      date: DateTime.parse(hours['date'] as String),
      start: _parseTime(hours['start'] as String),
      end: _parseTime(hours['end'] as String),
      endsNextDay: hours['endsNextDay'] as bool,
      durationMinutes: hours['durationMinutes'] as int,
      cancelled: hours['cancelled'] as bool,
      onBehalfOf: e['onBehalf'] as bool,
      by: e['by'] as String?,
      comment: e['comment'] as String?,
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  static String _time(LocalTime t) => '${_two(t.hour)}:${_two(t.minute)}';

  static LocalTime _parseTime(String v) =>
      LocalTime(int.parse(v.substring(0, 2)), int.parse(v.substring(3, 5)));
}
