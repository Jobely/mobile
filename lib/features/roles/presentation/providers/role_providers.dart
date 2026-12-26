import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/roles/data/unconfigured_role_repository.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

final Provider<RoleRepository> roleRepositoryProvider =
    Provider<RoleRepository>((Ref ref) => const UnconfiguredRoleRepository());

final FutureProvider<List<RoleType>> rolesProvider =
    FutureProvider.autoDispose<List<RoleType>>((Ref ref) {
      ref.watch(appLanguageProvider);
      return ref.read(roleRepositoryProvider).loadRoles();
    }, retry: noRetry);

final FutureProvider<WorkGroups> groupsProvider =
    FutureProvider.autoDispose<WorkGroups>(
      (Ref ref) => ref.read(roleRepositoryProvider).loadGroups(),
      retry: noRetry,
    );

/// Personnes à placer dans un groupe.
final FutureProvider<List<PersonRef>> groupPeopleProvider =
    FutureProvider.autoDispose<List<PersonRef>>(
      (Ref ref) async => <PersonRef>[
        for (final TeamMember m in await ref.watch(membersProvider.future))
          (id: m.id, name: m.name),
      ],
      retry: noRetry,
    );

/// Sans compte, impossible de valider des heures ou des absences.
final FutureProvider<List<PersonRef>> leaderCandidatesProvider =
    FutureProvider.autoDispose<List<PersonRef>>(
      (Ref ref) async => <PersonRef>[
        for (final TeamMember m in await ref.watch(membersProvider.future))
          if (m.hasAccount) (id: m.id, name: m.name),
      ],
      retry: noRetry,
    );

/// Types de responsabilité, attributions et groupes : un changement de l'un se
/// voit dans les autres et sur la fiche des personnes.
class RolesController extends AsyncActionNotifier {
  RoleRepository get _repository => ref.read(roleRepositoryProvider);

  Future<bool> saveType(
    RoleType? before, {
    required String name,
    required Set<RoleRight> rights,
  }) => _do(
    () => _repository.saveType(id: before?.id, name: name, rights: rights),
  );

  Future<bool> setTypeActive(RoleType type, {required bool active}) =>
      _do(() => _repository.setTypeActive(type.id, active: active));

  Future<bool> setRoles(String employeeId, RoleChoices choices) =>
      _do(() => _repository.setRoles(employeeId, choices));

  Future<bool> saveGroup(
    WorkGroup? before, {
    required String name,
    required Set<String> memberIds,
    required Set<String> leaderIds,
  }) => _do(
    () => _repository.saveGroup(
      id: before?.id,
      name: name,
      memberIds: memberIds,
      leaderIds: leaderIds,
    ),
  );

  Future<bool> closeGroup(WorkGroup group) =>
      _do(() => _repository.closeGroup(group.id));

  Future<bool> _do(Future<void> Function() action) async {
    final bool? ok = await run<bool>(() async {
      await action();
      return true;
    });
    if (!(ok ?? false)) return false;
    ref
      ..invalidate(rolesProvider)
      ..invalidate(groupsProvider)
      ..invalidate(employeeFileProvider);
    return true;
  }
}

final AsyncNotifierProvider<RolesController, void> rolesControllerProvider =
    AsyncNotifierProvider.autoDispose<RolesController, void>(
      RolesController.new,
    );
