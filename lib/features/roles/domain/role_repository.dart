import 'package:jobely/features/roles/domain/role_models.dart';

abstract interface class RoleRepository {
  Future<List<RoleSummary>> loadRoles();

  Future<RoleDetails> loadRole(String roleId);

  /// Chaque modification est vérifiée et journalisée côté serveur.
  Future<void> setPermission({
    required String roleId,
    required String permissionKey,
    required bool granted,
  });
}
