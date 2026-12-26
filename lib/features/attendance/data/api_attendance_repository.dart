import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';

class ApiAttendanceRepository implements AttendanceRepository {
  const ApiAttendanceRepository(this._api);

  final ApiClient _api;

  @override
  Future<WeekHours> loadWeek(DateTime weekStart, {String? employeeId}) =>
      loadRange(
        weekStart,
        DateTime(weekStart.year, weekStart.month, weekStart.day + 6),
        employeeId: employeeId,
      );

  @override
  Future<WeekHours> loadRange(
    DateTime from,
    DateTime to, {
    String? employeeId,
  }) async {
    final JsonMap json = await _api.get(
      '/time-entries',
      query: <String, String>{
        'from': _day(from),
        'to': _day(to),
        if (employeeId != null) 'employeeId': employeeId,
      },
    );
    return WeekHours(
      weekStart: from,
      weekEnd: to,
      declaredMinutes: json['declaredMinutes'] as int,
      entries: <TimesheetEntry>[
        for (final JsonMap e in (json['items'] as List<dynamic>).cast())
          parseEntry(e),
      ],
    );
  }

  @override
  Future<TimesheetEntry> submit(
    TimesheetDraft draft, {
    OnBehalf? onBehalf,
  }) async => parseEntry(
    await _api.post('/time-entries', <String, dynamic>{
      ..._body(draft),
      if (onBehalf != null) ...<String, dynamic>{
        'employeeId': onBehalf.employeeId,
        'reason': onBehalf.reason,
      },
    }),
  );

  @override
  Future<TimesheetDetails> loadEntry(String entryId) async {
    final JsonMap json = await _api.get('/time-entries/$entryId');
    final JsonMap employee = json['employee'] as JsonMap;
    return TimesheetDetails(
      employeeId: employee['id'] as String,
      employeeName: _name(employee),
      entry: parseEntry(json),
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
      _act(entry, 'cancel', reason);

  @override
  Future<void> maintain(TimesheetEntry entry, {required String reason}) =>
      _act(entry, 'maintain', reason);

  @override
  Future<void> confirm(TimesheetEntry entry) => _act(entry, 'confirm');

  @override
  Future<void> sendBack(
    TimesheetEntry entry, {
    required SendBackKind kind,
    required String reason,
  }) => _act(entry, switch (kind) {
    SendBackKind.correction => 'request-correction',
    SendBackKind.dispute => 'contest',
  }, reason);

  Future<void> _act(TimesheetEntry entry, String action, [String? reason]) =>
      _api.post('/time-entries/${entry.id}/$action', <String, dynamic>{
        'version': entry.version,
        if (reason != null) 'reason': reason,
      });

  @override
  Future<HoursTodo> loadTodo() async {
    final JsonMap json = await _api.get('/time-entries/todo');
    return HoursTodo(
      toReview: json['toReview'] as int,
      toAnswer: <({String id, DateTime date})>[
        for (final JsonMap e in (json['toAnswer'] as List<dynamic>).cast())
          (id: e['id'] as String, date: DateTime.parse(e['date'] as String)),
      ],
    );
  }

  @override
  Future<List<WorkCategory>> loadCategories() =>
      _loadCategories('/work-categories');

  @override
  Future<List<WorkCategory>> loadAllCategories() =>
      _loadCategories('/work-categories/all');

  Future<List<WorkCategory>> _loadCategories(String path) async {
    final JsonMap json = await _api.get(path);
    return _categories(json['items'] as List<dynamic>);
  }

  @override
  Future<void> createCategory(String name) =>
      _api.post('/work-categories', <String, dynamic>{'name': name});

  /// N'envoie que ce qui change, sans écraser le réglage d'un autre.
  @override
  Future<void> updateCategory(WorkCategory before, WorkCategory after) async {
    final JsonMap changes = <String, dynamic>{
      if (after.name != before.name) 'name': after.name,
      if (after.isActive != before.isActive) 'isActive': after.isActive,
    };
    if (changes.isNotEmpty) {
      await _api.patch('/work-categories/${before.id}', changes);
    }
  }

  @override
  Future<MonthSummary> loadMonth(DateTime month) async {
    final JsonMap json = await _api.get(_monthPath(month));
    return MonthSummary(
      closed: json['status'] == 'closed',
      ended: json['ended'] as bool,
      canClose: json['canClose'] as bool,
      canReopen: json['canReopen'] as bool,
      totalMinutes: json['totalMinutes'] as int,
      pendingCount: json['pendingCount'] as int,
      pendingAbsences: json['pendingAbsences'] as int,
      absencesChanged: json['absencesChanged'] as bool,
      members: <MonthMember>[
        for (final JsonMap e in (json['employees'] as List<dynamic>).cast())
          MonthMember(
            id: e['id'] as String,
            name: _name(e),
            minutes: e['minutes'] as int,
            pending: e['pending'] as int,
            absences: <MonthAbsence>[
              for (final JsonMap a in (e['absences'] as List<dynamic>).cast())
                MonthAbsence(
                  typeName: a['typeName'] as String?,
                  days: (a['days'] as num).toDouble(),
                  paid: a['isPaid'] as bool,
                ),
            ],
          ),
      ],
      pending: <MonthPending>[
        for (final JsonMap e in (json['pending'] as List<dynamic>).cast())
          MonthPending(
            id: e['id'] as String,
            name: _name(e['employee'] as JsonMap),
            date: DateTime.parse(e['date'] as String),
            status: _status(e['status']),
          ),
      ],
      history: <MonthEvent>[
        for (final JsonMap e in (json['history'] as List<dynamic>).cast())
          MonthEvent(
            reopened: e['type'] == 'reopened',
            at: DateTime.parse(e['at'] as String).toLocal(),
            by: e['by'] as String?,
            comment: e['comment'] as String?,
          ),
      ],
    );
  }

  @override
  Future<WeekHours> loadMemberMonth(DateTime month, String employeeId) =>
      loadRange(
        DateTime(month.year, month.month),
        DateTime(month.year, month.month + 1, 0),
        employeeId: employeeId,
      );

  @override
  Future<void> closeMonth(DateTime month) =>
      _api.post('${_monthPath(month)}/close', const <String, dynamic>{});

  @override
  Future<void> reopenMonth(DateTime month, {required String reason}) => _api
      .post('${_monthPath(month)}/reopen', <String, dynamic>{'reason': reason});

  static String _monthPath(DateTime m) =>
      '/time-periods/${_day(m).substring(0, 7)}';

  static String _name(JsonMap e) => '${e['firstName']} ${e['lastName']}';

  static TimesheetStatus _status(Object? v) => switch (v) {
    'submitted' => TimesheetStatus.submitted,
    'confirmed' => TimesheetStatus.confirmed,
    'disputed' => TimesheetStatus.disputed,
    'correction_requested' => TimesheetStatus.correctionRequested,
    'corrected' => TimesheetStatus.corrected,
    'closed' => TimesheetStatus.closed,
    _ => throw const AppFailure(AppFailureType.unknown),
  };

  static List<WorkCategory> _categories(List<dynamic>? list) => <WorkCategory>[
    for (final JsonMap c in (list ?? const <dynamic>[]).cast())
      WorkCategory(
        id: c['id'] as String,
        name: c['name'] as String,
        isActive: c['isActive'] as bool? ?? true,
      ),
  ];

  /// Heures locales, sans durée : le serveur la calcule.
  static JsonMap _body(TimesheetDraft d) => <String, dynamic>{
    'date': _day(d.date),
    'start': _time(d.start),
    'end': _time(d.end),
    'breakMinutes': d.breakMinutes,
    'categoryIds': <String>[for (final WorkCategory c in d.categories) c.id],
    if (d.project != null) 'activity': d.project,
    if (d.comment != null) 'comment': d.comment,
  };

  /// Aussi utilisé par la liste à contrôler (équipe).
  static TimesheetEntry parseEntry(JsonMap e) => TimesheetEntry(
    id: e['id'] as String,
    date: DateTime.parse(e['date'] as String),
    start: _parseTime(e['start'] as String),
    end: _parseTime(e['end'] as String),
    endsNextDay: e['endsNextDay'] as bool,
    breakMinutes: e['breakMinutes'] as int,
    durationMinutes: e['durationMinutes'] as int,
    status: _status(e['status']),
    cancelled: e['cancelled'] as bool,
    version: e['version'] as int,
    own: e['own'] as bool,
    editable: e['editable'] as bool,
    canConfirm: e['canConfirm'] as bool,
    canContest: e['canContest'] as bool,
    onBehalfOf: e['onBehalf'] as bool,
    submittedBy: e['submittedBy'] as String?,
    reason: e['reason'] as String?,
    categories: _categories(e['categories'] as List<dynamic>?),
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
        'maintained' => TimesheetEventType.maintained,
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
      categories: _categories(hours['categories'] as List<dynamic>?),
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
