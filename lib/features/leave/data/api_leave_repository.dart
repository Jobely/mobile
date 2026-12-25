import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

class ApiLeaveRepository implements LeaveRepository {
  const ApiLeaveRepository(this._api);

  final ApiClient _api;

  @override
  Future<LeaveAccount> loadAccount({String? employeeId}) async => _account(
    await _api.get(
      '/leave/balances',
      query: employeeId == null
          ? null
          : <String, String>{'employeeId': employeeId},
    ),
  );

  @override
  Future<void> adjustBalance(LeaveAdjustment a) =>
      _api.post('/leave/balances/adjust', <String, dynamic>{
        'employeeId': a.employeeId,
        'typeId': a.typeId,
        'days': a.days,
        'reason': a.reason,
      });

  @override
  Future<LeaveSettings> loadSettings() async =>
      _settings(await _api.get('/leave/settings'));

  @override
  Future<void> saveWorkingDays(List<int> days) =>
      _api.put('/leave/settings', <String, dynamic>{'workingDays': days});

  @override
  Future<void> createType(LeaveTypeRules rules) =>
      _api.post('/leave/types', _rules(rules)..remove('isActive'));

  /// N'envoie que ce qui change : un réglage modifié entre-temps par quelqu'un
  /// d'autre n'est pas écrasé.
  @override
  Future<void> updateType(LeaveTypeRules before, LeaveTypeRules after) async {
    final JsonMap old = _rules(before);
    final JsonMap changes = _rules(after)
      ..removeWhere((String key, Object? value) => value == old[key]);
    if (changes.isNotEmpty) {
      await _api.patch('/leave/types/${before.id}', changes);
    }
  }

  @override
  Future<List<Holiday>> loadHolidays(int year) async {
    final JsonMap json = await _api.get(
      '/leave/holidays',
      query: <String, String>{'year': '$year'},
    );
    return <Holiday>[
      for (final JsonMap h in (json['items'] as List<dynamic>).cast())
        Holiday(
          id: h['id'] as String,
          date: DateTime.parse(h['date'] as String),
          name: h['name'] as String,
          halfDay: h['halfDay'] as bool,
        ),
    ];
  }

  @override
  Future<void> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  }) => _api.post('/leave/holidays', <String, dynamic>{
    'date': _day(date),
    'name': name,
    'halfDay': halfDay,
  });

  @override
  Future<void> removeHoliday(String id) => _api.delete('/leave/holidays/$id');

  @override
  Future<List<YearEndType>> loadYearEnd(int year, {double? keepDays}) async {
    final JsonMap json = await _api.get(
      '/leave/year-end/$year',
      query: keepDays == null
          ? null
          : <String, String>{'keepDays': '$keepDays'},
    );
    return <YearEndType>[
      for (final JsonMap t in _items(json, 'types'))
        YearEndType(
          id: t['id'] as String,
          name: t['name'] as String,
          ended: t['ended'] as bool,
          members: <YearEndMember>[
            for (final JsonMap e in _items(t, 'employees'))
              YearEndMember(
                id: e['id'] as String,
                name: _name(e),
                days: _days(e['days']),
                excess: _days(e['excess']),
              ),
          ],
        ),
    ];
  }

  @override
  Future<void> limitCarryOver(CarryOverLimit l) =>
      _api.post('/leave/year-end/${l.year}', <String, dynamic>{
        'typeId': l.typeId,
        'keepDays': l.keepDays,
        'employeeIds': l.employeeIds,
        'reason': l.reason,
      });

  @override
  Future<List<LeaveType>> loadTypes() async => <LeaveType>[
    for (final JsonMap t in _items(await _api.get('/leave/types')))
      LeaveType(
        id: t['id'] as String,
        label: t['name'] as String,
        needsApproval: t['needsApproval'] as bool,
      ),
  ];

  @override
  Future<LeavePreview> preview(LeaveRequestDraft draft) async {
    final JsonMap json = await _api.post(
      '/leave/requests/preview',
      _draft(draft),
    );
    final JsonMap? balance = json['balance'] as JsonMap?;
    return LeavePreview(
      days: _days(json['days']),
      immediate: json['immediate'] as bool,
      balanceDays: balance == null ? null : _days(balance['current']),
      balanceAfterDays: balance == null ? null : _days(balance['after']),
      issues: <LeaveIssue>[
        for (final JsonMap i in _items(json, 'issues'))
          LeaveIssue(switch (i['code']) {
            'no_counted_day' => LeaveIssueType.noCountedDay,
            'too_old' => LeaveIssueType.tooOld,
            'overlap' => LeaveIssueType.overlap,
            'balance_insufficient' => LeaveIssueType.balanceInsufficient,
            'hours_declared' => LeaveIssueType.hoursDeclared,
            'month_closed' => LeaveIssueType.monthClosed,
            _ => throw const AppFailure(AppFailureType.unknown),
          }, blocking: i['blocking'] as bool),
      ],
    );
  }

  @override
  Future<void> submit(LeaveRequestDraft draft, {String? comment}) =>
      _api.post('/leave/requests', <String, dynamic>{
        ..._draft(draft),
        if (comment != null) 'comment': comment,
      });

  @override
  Future<List<LeaveRequest>> loadRequests({String? employeeId}) async =>
      _requests(
        await _api.get(
          '/leave/requests',
          query: employeeId == null
              ? null
              : <String, String>{'employeeId': employeeId},
        ),
      );

  @override
  Future<LeaveDetails> loadRequest(String id) async {
    final JsonMap json = await _api.get('/leave/requests/$id');
    return LeaveDetails(
      request: _request(json),
      history: <LeaveEvent>[
        for (final JsonMap e in _items(json, 'history'))
          LeaveEvent(
            type: switch (e['type']) {
              'submitted' => LeaveEventType.submitted,
              'declared' => LeaveEventType.declared,
              'recorded' => LeaveEventType.recorded,
              'approved' => LeaveEventType.approved,
              'rejected' => LeaveEventType.rejected,
              'withdrawn' => LeaveEventType.withdrawn,
              'canceled' => LeaveEventType.cancelled,
              _ => throw const AppFailure(AppFailureType.unknown),
            },
            at: DateTime.parse(e['at'] as String).toLocal(),
            by: e['by'] as String?,
            comment: e['comment'] as String?,
          ),
      ],
    );
  }

  @override
  Future<List<LeaveRequest>> loadToDecide() async =>
      _requests(await _api.get('/leave/requests/review'));

  @override
  Future<int> countToDecide() async =>
      (await _api.get('/leave/todo'))['toReview'] as int;

  @override
  Future<List<LeaveRequest>> loadAbsences(DateTime from, DateTime to) async =>
      _requests(
        await _api.get(
          '/leave/absences',
          query: <String, String>{'from': _day(from), 'to': _day(to)},
        ),
      );

  @override
  Future<void> approve(String id) =>
      _api.post('/leave/requests/$id/approve', const <String, dynamic>{});

  @override
  Future<void> reject(String id, {required String reason}) => _api.post(
    '/leave/requests/$id/reject',
    <String, dynamic>{'reason': reason},
  );

  @override
  Future<void> cancel(String id, {String? reason}) => _api.post(
    '/leave/requests/$id/cancel',
    <String, dynamic>{if (reason != null) 'reason': reason},
  );

  static JsonMap _draft(LeaveRequestDraft d) => <String, dynamic>{
    'typeId': d.typeId,
    'start': _day(d.start),
    'end': _day(d.end),
    'startHalf': d.startHalf,
    'endHalf': d.endHalf,
    if (d.employeeId != null) 'employeeId': d.employeeId,
  };

  static Iterable<JsonMap> _items(JsonMap json, [String key = 'items']) =>
      (json[key] as List<dynamic>).cast();

  static double _days(Object? v) => (v! as num).toDouble();

  static String _name(JsonMap e) => '${e['firstName']} ${e['lastName']}';

  static List<LeaveRequest> _requests(JsonMap json) => <LeaveRequest>[
    for (final JsonMap r in _items(json)) _request(r),
  ];

  static LeaveRequest _request(JsonMap r) {
    final JsonMap employee = r['employee'] as JsonMap;
    final JsonMap? advice = r['advice'] as JsonMap?;
    return LeaveRequest(
      id: r['id'] as String,
      employeeId: employee['id'] as String,
      employeeName: _name(employee),
      typeLabel: r['typeName'] as String?,
      start: DateTime.parse(r['start'] as String),
      startHalf: r['startHalf'] as bool,
      end: DateTime.parse(r['end'] as String),
      endHalf: r['endHalf'] as bool,
      days: _days(r['days']),
      status: switch (r['status']) {
        'pending' => LeaveStatus.pending,
        'approved' => LeaveStatus.approved,
        'rejected' => LeaveStatus.rejected,
        'canceled' => LeaveStatus.cancelled,
        'withdrawn' => LeaveStatus.withdrawn,
        _ => throw const AppFailure(AppFailureType.unknown),
      },
      declared: r['declared'] as bool,
      comment: r['comment'] as String?,
      own: r['own'] as bool,
      canDecide: r['canDecide'] as bool,
      canWithdraw: r['canWithdraw'] as bool,
      canCancel: r['canCancel'] as bool,
      advice: advice == null
          ? null
          : LeaveAdvice(
              balanceInsufficient: advice['balanceInsufficient'] as bool,
              hoursDeclared: advice['hoursDeclared'] as bool,
              monthClosed: advice['monthClosed'] as bool,
              absentCount: advice['absentCount'] as int,
              absent: <TeamAbsence>[
                for (final JsonMap a in _items(advice, 'absent'))
                  TeamAbsence(
                    name: _name(a),
                    start: DateTime.parse(a['start'] as String),
                    end: DateTime.parse(a['end'] as String),
                    pending: a['pending'] as bool,
                  ),
              ],
            ),
    );
  }

  static JsonMap _rules(LeaveTypeRules t) => <String, dynamic>{
    'name': t.name,
    'isPaid': t.isPaid,
    'requiresBalance': t.requiresBalance,
    'needsApproval': t.needsApproval,
    'overdraw': t.blocksOverdraw ? 'block' : 'warn',
    'daysPerMonth': t.daysPerMonth,
    'maxDaysBack': t.maxDaysBack,
    'isConfidential': t.isConfidential,
    'isActive': t.isActive,
  };

  static LeaveSettings _settings(JsonMap json) => LeaveSettings(
    workingDays: (json['workingDays'] as List<dynamic>).cast<int>(),
    types: <LeaveTypeRules>[
      for (final JsonMap t in (json['types'] as List<dynamic>).cast())
        LeaveTypeRules(
          id: t['id'] as String,
          name: t['name'] as String,
          isPaid: t['isPaid'] as bool,
          requiresBalance: t['requiresBalance'] as bool,
          needsApproval: t['needsApproval'] as bool,
          blocksOverdraw: t['overdraw'] == 'block',
          daysPerMonth: (t['daysPerMonth'] as num?)?.toDouble(),
          maxDaysBack: t['maxDaysBack'] as int?,
          isConfidential: t['isConfidential'] as bool,
          isActive: t['isActive'] as bool,
        ),
    ],
  );

  static LeaveAccount _account(JsonMap json) => LeaveAccount(
    employeeId: json['employeeId'] as String,
    canAdjust: json['canAdjust'] as bool,
    balances: <LeaveBalance>[
      for (final JsonMap b in (json['balances'] as List<dynamic>).cast())
        LeaveBalance(
          typeId: b['typeId'] as String,
          name: b['name'] as String,
          days: (b['days'] as num).toDouble(),
          pendingDays: (b['pendingDays'] as num).toDouble(),
          daysPerMonth: (b['daysPerMonth'] as num?)?.toDouble(),
        ),
    ],
    movements: <LeaveMovement>[
      for (final JsonMap m in (json['movements'] as List<dynamic>).cast())
        LeaveMovement(
          type: switch (m['type']) {
            'accrual' => LeaveMovementType.credit,
            'taken' => LeaveMovementType.taken,
            'adjustment' => LeaveMovementType.adjustment,
            'carry_over' => LeaveMovementType.carryOver,
            'expiry' => LeaveMovementType.expiry,
            'reversal' => LeaveMovementType.reversal,
            'departure' => LeaveMovementType.departure,
            _ => throw const AppFailure(AppFailureType.unknown),
          },
          typeName: m['typeName'] as String,
          days: (m['days'] as num).toDouble(),
          date: DateTime.parse(m['date'] as String),
          reason: m['reason'] as String?,
          by: m['by'] as String?,
        ),
    ],
  );

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);
}
