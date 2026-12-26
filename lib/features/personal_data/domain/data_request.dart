/// Informations de sa fiche dont on peut demander la correction ; le nom est
/// celui attendu par le serveur.
enum FileField {
  firstName(maxLength: 100, clearable: false),
  lastName(maxLength: 100, clearable: false),
  jobTitle(maxLength: 120),
  workEmail(maxLength: 254),
  workPhone(maxLength: 40),
  employeeNumber(maxLength: 50),
  hiredOn(maxLength: 10);

  const FileField({required this.maxLength, this.clearable = true});

  final int maxLength;

  /// Une information facultative peut être vidée.
  final bool clearable;

  static FileField? fromCode(Object? code) => values.asNameMap()[code];
}

enum DataRequestStatus {
  received,
  inProgress,
  fulfilled,
  rejected,
  withdrawn;

  bool get isOpen => this == received || this == inProgress;
}

/// Demande de rectification.
class DataRequest {
  const DataRequest({
    required this.id,
    required this.status,
    required this.receivedAt,
    required this.dueAt,
    this.field,
    this.value,
    this.message,
    this.closedAt,
    this.answer,
    this.handledBy,
  });

  final String id;

  /// `null` : demande libre, décrite par [message].
  final FileField? field;

  /// Bonne valeur ; `null` avec un [field] : information à effacer.
  final String? value;
  final String? message;
  final DataRequestStatus status;
  final DateTime receivedAt;

  /// Réponse attendue avant cette date.
  final DateTime dueAt;
  final DateTime? closedAt;

  /// Réponse ou motif de refus, lu par la personne.
  final String? answer;
  final String? handledBy;
}

/// Sa fiche et ses propres demandes, celles en attente d'abord.
class OwnDataRequests {
  const OwnDataRequests({required this.file, required this.items});

  final Map<FileField, String?> file;
  final List<DataRequest> items;

  /// Une seule demande à la fois pour une même information.
  bool isPending(FileField field) =>
      items.any((DataRequest r) => r.field == field && r.status.isOpen);
}

/// Demande vue par la personne qui la traite.
class TeamDataRequest {
  const TeamDataRequest({
    required this.request,
    required this.employeeId,
    required this.employeeName,
    required this.archived,
    required this.own,
    required this.canDecide,
    this.current,
  });

  final DataRequest request;
  final String employeeId;
  final String employeeName;

  /// Parti : sa fiche ne change plus.
  final bool archived;
  final bool own;

  /// Personne ne traite sa propre demande, sauf le propriétaire.
  final bool canDecide;

  /// Valeur actuelle dans la fiche.
  final String? current;
}
