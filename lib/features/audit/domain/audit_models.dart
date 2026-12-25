enum AuditCategory { access, roles, payroll, hours, leave, team, subscription }

/// Entrée du journal d'audit (qui a fait quoi, quand). Aucun montant.
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.at,
    this.category,
    this.denied = false,
    this.actor,
    this.about,
  });

  final String id;

  /// Code stable du serveur (« payroll.validated »).
  final String action;
  final DateTime at;

  /// `null` : rubrique plus récente que cette version de l'application.
  final AuditCategory? category;

  /// Tentative refusée.
  final bool denied;

  /// `null` : opération automatique, ou faite par l'équipe Jobely.
  final String? actor;

  /// Collaborateur concerné, si ce n'est pas l'auteur.
  final String? about;
}

/// Les plus récentes d'abord ; [nextCursor] est `null` à la fin du journal.
class AuditPageData {
  const AuditPageData({required this.items, this.nextCursor});

  final List<AuditEntry> items;
  final String? nextCursor;
}
