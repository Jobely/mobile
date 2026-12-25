import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/leave/data/unconfigured_leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

/// Organisation des congés et soldes. Les demandes ne sont pas encore servies
/// par l'API : elles gardent le comportement « non configuré ».
class ApiLeaveRepository extends UnconfiguredLeaveRepository {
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
