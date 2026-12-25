import 'package:jobely/features/team/domain/team_models.dart';

abstract interface class TeamRepository {
  /// Heures à contrôler par l'utilisateur connecté.
  Future<TeamOverview> loadTeam();

  /// En poste, ou partis si [departed].
  Future<List<TeamMember>> loadMembers({bool departed = false});

  Future<EmployeeFile> loadEmployee(String id);

  /// Le responsable contrôle les heures de ses collaborateurs directs ;
  /// `null` : aucun responsable.
  Future<void> setManager(String employeeId, String? managerId);

  /// `null` : aujourd'hui, à l'heure de l'entreprise.
  Future<Departure> previewDeparture(String employeeId, DateTime? leftOn);

  /// Archive la fiche : accès coupé, congés soldés, rien de supprimé.
  Future<void> recordDeparture(String employeeId, DateTime? leftOn);

  Future<void> restore(String employeeId);

  Future<TeamSchedule> loadSchedule();

  Future<ReportsOverview> loadReports();
}
