import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

class UnconfiguredRoleRepository implements RoleRepository {
  const UnconfiguredRoleRepository();

  @override
  Future<List<RoleType>> loadRoles() => notConfigured();

  @override
  Future<void> saveType({
    required String name,
    required Set<RoleRight> rights,
    String? id,
  }) => notConfigured();

  @override
  Future<void> setTypeActive(String id, {required bool active}) =>
      notConfigured();

  @override
  Future<void> setRoles(String employeeId, RoleChoices choices) =>
      notConfigured();

  @override
  Future<WorkGroups> loadGroups() => notConfigured();

  @override
  Future<void> saveGroup({
    required String name,
    required Set<String> memberIds,
    required Set<String> leaderIds,
    String? id,
  }) => notConfigured();

  @override
  Future<void> closeGroup(String id) => notConfigured();
}
