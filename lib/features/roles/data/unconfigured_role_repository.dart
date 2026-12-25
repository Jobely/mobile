import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

class UnconfiguredRoleRepository implements RoleRepository {
  const UnconfiguredRoleRepository();

  @override
  Future<RoleHolders> loadRoles() => notConfigured();

  @override
  Future<RoleHolders> setRoles(String employeeId, Set<AssignableRole> roles) =>
      notConfigured();
}
