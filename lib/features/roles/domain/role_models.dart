class RoleSummary {
  const RoleSummary({
    required this.id,
    required this.label,
    required this.memberCount,
  });

  final String id;
  final String label;
  final int memberCount;
}

class RolePermission {
  const RolePermission({required this.key, required this.granted});

  /// Clé technique (ex. `payroll.view`), voir `AppPermissions`.
  final String key;
  final bool granted;
}

class RoleDetails {
  const RoleDetails({
    required this.role,
    required this.scopeLabel,
    required this.permissions,
  });

  final RoleSummary role;
  final String scopeLabel;
  final List<RolePermission> permissions;
}
