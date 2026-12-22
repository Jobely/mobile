import 'package:jobely/features/team/domain/team_models.dart';

abstract interface class TeamRepository {
  Future<TeamOverview> loadTeam();

  Future<void> confirmEntry(String entryId);

  /// Une contestation n'efface jamais la déclaration initiale.
  Future<void> contestEntry({required String entryId, required String reason});

  Future<EmployeeFile> loadEmployee(String id);

  Future<TeamSchedule> loadSchedule();

  Future<ReportsOverview> loadReports();
}
