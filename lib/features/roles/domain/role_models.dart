/// Responsabilités que le propriétaire peut confier. Le responsable d'équipe
/// se choisit depuis la fiche de ses collaborateurs.
enum AssignableRole {
  hr('hr_manager'),
  payroll('payroll_manager'),
  finance('finance_manager');

  const AssignableRole(this.code);

  /// Identifiant du rôle côté serveur.
  final String code;
}

class RoleHolder {
  const RoleHolder({required this.employeeId, required this.name});

  final String employeeId;
  final String name;
}

typedef RoleHolders = Map<AssignableRole, List<RoleHolder>>;
