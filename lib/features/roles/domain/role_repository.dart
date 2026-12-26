import 'package:jobely/features/roles/domain/role_models.dart';

/// Chaque changement prend effet aussitôt, vérifié et journalisé par le serveur.
abstract interface class RoleRepository {
  Future<List<RoleType>> loadRoles();

  /// Crée un type, ou change le nom et les droits de [id].
  Future<void> saveType({
    required String name,
    required Set<RoleRight> rights,
    String? id,
  });

  /// Suspend ou rend les droits de tous ceux qui portent ce type.
  Future<void> setTypeActive(String id, {required bool active});

  /// Remplace toutes les responsabilités d'une personne.
  Future<void> setRoles(String employeeId, RoleChoices choices);

  Future<WorkGroups> loadGroups();

  /// Crée un groupe, ou remplace le nom et les personnes de [id].
  Future<void> saveGroup({
    required String name,
    required Set<String> memberIds,
    required Set<String> leaderIds,
    String? id,
  });

  /// Le groupe disparaît, l'historique reste.
  Future<void> closeGroup(String id);
}
