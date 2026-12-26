import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/team/data/unconfigured_team_repository.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

final Provider<TeamRepository> teamRepositoryProvider =
    Provider<TeamRepository>((Ref ref) => const UnconfiguredTeamRepository());

final FutureProvider<TeamOverview> teamOverviewProvider =
    FutureProvider.autoDispose<TeamOverview>((Ref ref) {
      ref.watch(hoursRevisionProvider);
      return ref.read(teamRepositoryProvider).loadTeam();
    }, retry: noRetry);

final FutureProvider<List<TeamMember>> membersProvider =
    FutureProvider.autoDispose<List<TeamMember>>(
      (Ref ref) => ref.read(teamRepositoryProvider).loadMembers(),
      retry: noRetry,
    );

final FutureProvider<List<TeamMember>> formerMembersProvider =
    FutureProvider.autoDispose<List<TeamMember>>(
      (Ref ref) => ref.read(teamRepositoryProvider).loadMembers(departed: true),
      retry: noRetry,
    );

typedef DepartureQuery = ({String id, DateTime? leftOn});

final FutureProviderFamily<Departure, DepartureQuery> departureProvider =
    FutureProvider.autoDispose.family<Departure, DepartureQuery>((
      Ref ref,
      DepartureQuery q,
    ) {
      ref.watch(appLanguageProvider);
      return ref.read(teamRepositoryProvider).previewDeparture(q.id, q.leftOn);
    }, retry: noRetry);

final FutureProviderFamily<EmployeeFile, String> employeeFileProvider =
    FutureProvider.autoDispose.family<EmployeeFile, String>((
      Ref ref,
      String id,
    ) {
      ref.watch(hoursRevisionProvider);
      return ref.read(teamRepositoryProvider).loadEmployee(id);
    }, retry: noRetry);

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

/// Départ et réintégration d'un collaborateur.
class MemberStatusController extends AsyncActionNotifier {
  TeamRepository get _repository => ref.read(teamRepositoryProvider);

  Future<bool> recordDeparture(String id, DateTime? leftOn) =>
      _do(id, () => _repository.recordDeparture(id, leftOn));

  Future<bool> restore(String id) => _do(id, () => _repository.restore(id));

  Future<bool> _do(String id, Future<void> Function() action) async {
    final bool? ok = await run<bool>(() async {
      await action();
      return true;
    });
    if (!(ok ?? false)) return false;
    ref
      ..invalidate(employeeFileProvider(id))
      ..invalidate(membersProvider)
      ..invalidate(formerMembersProvider);
    // Ses congés changent avec lui : soldes, demandes à traiter, absences.
    ref.read(leaveRevisionProvider.notifier).bump();
    return true;
  }
}

final AsyncNotifierProvider<MemberStatusController, void>
memberStatusControllerProvider =
    AsyncNotifierProvider.autoDispose<MemberStatusController, void>(
      MemberStatusController.new,
    );

class SetManagerController extends AsyncActionNotifier {
  Future<bool> choose(String employeeId, String? managerId) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(teamRepositoryProvider).setManager(employeeId, managerId);
      return true;
    });
    if (ok ?? false) ref.invalidate(employeeFileProvider(employeeId));
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SetManagerController, void>
setManagerControllerProvider =
    AsyncNotifierProvider.autoDispose<SetManagerController, void>(
      SetManagerController.new,
    );
