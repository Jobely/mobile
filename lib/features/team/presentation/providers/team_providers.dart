import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/team/data/unconfigured_team_repository.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

final Provider<TeamRepository> teamRepositoryProvider =
    Provider<TeamRepository>((Ref ref) => const UnconfiguredTeamRepository());

final FutureProvider<TeamOverview> teamOverviewProvider =
    FutureProvider.autoDispose<TeamOverview>(
      (Ref ref) => ref.read(teamRepositoryProvider).loadTeam(),
      retry: noRetry,
    );

final FutureProviderFamily<EmployeeFile, String> employeeFileProvider =
    FutureProvider.autoDispose.family<EmployeeFile, String>(
      (Ref ref, String id) => ref.read(teamRepositoryProvider).loadEmployee(id),
      retry: noRetry,
    );

final FutureProvider<TeamSchedule> teamScheduleProvider =
    FutureProvider.autoDispose<TeamSchedule>(
      (Ref ref) => ref.read(teamRepositoryProvider).loadSchedule(),
      retry: noRetry,
    );

final FutureProvider<ReportsOverview> reportsProvider =
    FutureProvider.autoDispose<ReportsOverview>(
      (Ref ref) => ref.read(teamRepositoryProvider).loadReports(),
      retry: noRetry,
    );

class ReviewTimesheetController extends AsyncActionNotifier {
  Future<bool> confirm(String entryId) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(teamRepositoryProvider).confirmEntry(entryId);
      return true;
    });
    if (ok ?? false) ref.invalidate(teamOverviewProvider);
    return ok ?? false;
  }

  Future<bool> contest(String entryId, String reason) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(teamRepositoryProvider)
          .contestEntry(entryId: entryId, reason: reason);
      return true;
    });
    if (ok ?? false) ref.invalidate(teamOverviewProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<ReviewTimesheetController, void>
reviewTimesheetControllerProvider =
    AsyncNotifierProvider.autoDispose<ReviewTimesheetController, void>(
      ReviewTimesheetController.new,
    );
