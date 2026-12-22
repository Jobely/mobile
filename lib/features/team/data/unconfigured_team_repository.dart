import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

class UnconfiguredTeamRepository implements TeamRepository {
  const UnconfiguredTeamRepository();

  @override
  Future<TeamOverview> loadTeam() => notConfigured();

  @override
  Future<void> confirmEntry(String entryId) => notConfigured();

  @override
  Future<void> contestEntry({
    required String entryId,
    required String reason,
  }) => notConfigured();

  @override
  Future<EmployeeFile> loadEmployee(String id) => notConfigured();

  @override
  Future<TeamSchedule> loadSchedule() => notConfigured();

  @override
  Future<ReportsOverview> loadReports() => notConfigured();
}
