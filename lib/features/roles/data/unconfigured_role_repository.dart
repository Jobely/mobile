import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

class UnconfiguredRoleRepository implements RoleRepository {
  const UnconfiguredRoleRepository();

  @override
  Future<List<RoleSummary>> loadRoles() => notConfigured();

  @override
  Future<RoleDetails> loadRole(String roleId) => notConfigured();

  @override
  Future<void> setPermission({
    required String roleId,
    required String permissionKey,
    required bool granted,
  }) => notConfigured();
}
