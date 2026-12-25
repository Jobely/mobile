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
  Future<List<TeamMember>> loadMembers() async {
    final List<TeamMember> members = <TeamMember>[];
    String? cursor;
    do {
      final JsonMap page = await _api.get(
        '/employees',
        query: <String, String>{
          'limit': '100',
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
    final JsonMap? manager = e['manager'] as JsonMap?;
    final JsonMap? department = e['department'] as JsonMap?;
    final String? hiredOn = e['hiredOn'] as String?;
    return EmployeeFile(
      id: e['id'] as String,
      name: _name(e),
      jobTitle: e['jobTitle'] as String?,
      teamName: department?['name'] as String?,
      managerId: manager?['id'] as String?,
      managerName: manager == null ? null : _name(manager),
      arrivalDate: hiredOn == null ? null : DateTime.parse(hiredOn),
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

  @override
  Future<void> setManager(String employeeId, String? managerId) => _api.put(
    '/employees/$employeeId/manager',
    <String, dynamic>{'managerId': managerId},
  );

  // Plannings et rapports : modules absents de l'API.
  @override
  Future<TeamSchedule> loadSchedule() => notConfigured();

  @override
  Future<ReportsOverview> loadReports() => notConfigured();
}
