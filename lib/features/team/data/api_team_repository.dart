import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/attendance/data/api_attendance_repository.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

class ApiTeamRepository implements TeamRepository {
  const ApiTeamRepository(this._api, this._attendance);

  final ApiClient _api;
  final ApiAttendanceRepository _attendance;

  @override
  Future<TeamOverview> loadTeam() async {
    final (JsonMap pending, JsonMap waiting) = await (
      _review('pending'),
      _review('waiting'),
    ).wait;
    return TeamOverview(
      pendingCount: pending['total'] as int,
      pending: _items(pending),
      waiting: _items(waiting),
    );
  }

  /// Les plus anciennes d'abord ; la suite apparaît au fil du traitement.
  Future<JsonMap> _review(String state) => _api.get(
    '/time-entries/review',
    query: <String, String>{'state': state, 'limit': '100'},
  );

  static List<TeamTimesheet> _items(JsonMap json) => <TeamTimesheet>[
    for (final JsonMap e in (json['items'] as List<dynamic>).cast())
      TeamTimesheet(
        memberId: (e['employee'] as JsonMap)['id'] as String,
        memberName: _name(e['employee'] as JsonMap),
        entry: ApiAttendanceRepository.parseEntry(e),
        // Premier envoi : rien à lire ; ensuite, motif ou réponse.
        lastComment: (e['lastEvent'] as JsonMap)['comment'] as String?,
      ),
  ];

  static String _name(JsonMap e) => '${e['firstName']} ${e['lastName']}';

  @override
  Future<List<TeamMember>> loadMembers({bool departed = false}) async {
    final List<TeamMember> members = <TeamMember>[];
    String? cursor;
    do {
      final JsonMap page = await _api.get(
        '/employees',
        query: <String, String>{
          'limit': '100',
          if (departed) 'status': 'archived',
          if (cursor != null) 'cursor': cursor,
        },
      );
      for (final JsonMap e in (page['items'] as List<dynamic>).cast()) {
        members.add(
          TeamMember(
            id: e['id'] as String,
            name: _name(e),
            jobTitle: e['jobTitle'] as String?,
            hasAccount: e['hasAccount'] as bool,
          ),
        );
      }
      cursor = page['nextCursor'] as String?;
    } while (cursor != null);
    return members;
  }

  @override
  Future<EmployeeFile> loadEmployee(String id) async {
    final JsonMap e = await _api.get('/employees/$id');
    final WeekHours? month = await _monthHours(id);
    final JsonMap? department = e['department'] as JsonMap?;
    final String? hiredOn = e['hiredOn'] as String?;
    final String? leftOn = e['leftOn'] as String?;
    return EmployeeFile(
      id: e['id'] as String,
      name: _name(e),
      jobTitle: e['jobTitle'] as String?,
      teamName: department?['name'] as String?,
      groups: <({String name, List<String> leaders})>[
        for (final JsonMap g
            in (e['groups'] as List<dynamic>? ?? const <dynamic>[]).cast())
          (
            name: g['name'] as String,
            leaders: <String>[
              for (final JsonMap l in (g['leaders'] as List<dynamic>).cast())
                _name(l),
            ],
          ),
      ],
      arrivalDate: hiredOn == null ? null : DateTime.parse(hiredOn),
      departed: e['status'] == 'archived',
      departureDate: leftOn == null ? null : DateTime.parse(leftOn),
      email: e['workEmail'] as String?,
      monthMinutes: month?.declaredMinutes,
      disputedCount: month?.entries
          .where((TimesheetEntry t) => t.needsAnswer)
          .length,
    );
  }

  /// `null` si l'utilisateur voit la fiche mais pas les heures.
  Future<WeekHours?> _monthHours(String id) async {
    final DateTime now = DateTime.now();
    try {
      return await _attendance.loadRange(
        DateTime(now.year, now.month),
        DateTime(now.year, now.month + 1, 0),
        employeeId: id,
      );
    } on AppFailure catch (e) {
      if (e.type != AppFailureType.forbidden &&
          e.type != AppFailureType.employeeNotFound) {
        rethrow;
      }
      return null;
    }
  }

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Future<Departure> previewDeparture(
    String employeeId,
    DateTime? leftOn,
  ) async {
    final JsonMap json = await _api.get(
      '/employees/$employeeId/departure',
      query: leftOn == null ? null : <String, String>{'leftOn': _day(leftOn)},
    );
    final String? day = json['leftOn'] as String?;
    return Departure(
      leftOn: day == null ? null : DateTime.parse(day),
      pendingRequests: json['pendingRequests'] as int,
      futureAbsences: json['futureAbsences'] as int,
      balances: <({String name, double days})>[
        for (final JsonMap b
            in ((json['balances'] ?? <dynamic>[]) as List<dynamic>).cast())
          (name: b['name'] as String, days: (b['days'] as num).toDouble()),
      ],
    );
  }

  @override
  Future<void> recordDeparture(String employeeId, DateTime? leftOn) =>
      _api.post('/employees/$employeeId/archive', <String, dynamic>{
        if (leftOn != null) 'leftOn': _day(leftOn),
      });

  @override
  Future<void> restore(String employeeId) =>
      _api.post('/employees/$employeeId/restore', const <String, dynamic>{});

  // Plannings et rapports : modules absents de l'API.
  @override
  Future<TeamSchedule> loadSchedule() => notConfigured();

  @override
  Future<ReportsOverview> loadReports() => notConfigured();
}
