import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

class UnconfiguredTeamRepository implements TeamRepository {
  const UnconfiguredTeamRepository();

  @override
  Future<TeamOverview> loadTeam() => notConfigured();

  @override
  Future<List<TeamMember>> loadMembers({bool departed = false}) =>
      notConfigured();

  @override
  Future<Departure> previewDeparture(String employeeId, DateTime? leftOn) =>
      notConfigured();

  @override
  Future<void> recordDeparture(String employeeId, DateTime? leftOn) =>
      notConfigured();

  @override
  Future<void> restore(String employeeId) => notConfigured();

  @override
  Future<void> setManager(String employeeId, String? managerId) =>
      notConfigured();

  @override
  Future<EmployeeFile> loadEmployee(String id) => notConfigured();

  @override
  Future<TeamSchedule> loadSchedule() => notConfigured();

  @override
  Future<ReportsOverview> loadReports() => notConfigured();
}
