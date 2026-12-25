import 'package:jobely/features/team/domain/team_models.dart';

abstract interface class TeamRepository {
  /// Heures à contrôler par l'utilisateur connecté.
  Future<TeamOverview> loadTeam();

  Future<List<TeamMember>> loadMembers();

  Future<EmployeeFile> loadEmployee(String id);

  /// Le responsable contrôle les heures de ses collaborateurs directs ;
  /// `null` : aucun responsable.
  Future<void> setManager(String employeeId, String? managerId);

  Future<TeamSchedule> loadSchedule();

  Future<ReportsOverview> loadReports();
}
