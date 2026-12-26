/// Entreprise dont la personne est seule propriétaire : elle part avec le compte.
class DeletedCompany {
  const DeletedCompany({
    required this.name,
    required this.people,
    this.keepsInvoices = false,
  });

  final String name;
  final int people;

  /// A déjà payé : son nom et ses factures sont gardés pour la comptabilité.
  final bool keepsInvoices;
}

/// Ce que supprimer son compte entraîne, décidé par le serveur.
class AccountDeletion {
  const AccountDeletion({
    required this.days,
    this.companies = const <DeletedCompany>[],
    this.plannedAt,
  });

  /// Délai avant la suppression d'une entreprise.
  final int days;
  final List<DeletedCompany> companies;

  /// Déjà demandée : date prévue.
  final DateTime? plannedAt;

  /// Sinon, le compte est effacé aussitôt.
  bool get withCompany => companies.isNotEmpty;
}

abstract interface class AccountDeletionRepository {
  Future<AccountDeletion> load();

  /// Date prévue, ou `null` : le compte n'existe plus et la session est fermée.
  Future<DateTime?> request();

  Future<void> cancel();
}
