enum AuditCategory { payroll, roles, hours, access, subscription }

/// Entrée du journal d'audit (qui a fait quoi, quand). Aucun montant.
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.actor,
    required this.at,
  });

  final String id;
  final AuditCategory category;
  final String title;
  final String actor;
  final DateTime at;
}
