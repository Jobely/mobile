import 'package:jobely/features/roles/domain/role_models.dart';

abstract interface class RoleRepository {
  Future<RoleHolders> loadRoles();

  /// Remplace toutes les responsabilités d'une personne. Effet immédiat,
  /// vérifié et journalisé par le serveur.
  Future<RoleHolders> setRoles(String employeeId, Set<AssignableRole> roles);
}
