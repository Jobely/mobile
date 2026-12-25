class LeaveType {
  const LeaveType({
    required this.id,
    required this.label,
    this.needsApproval = true,
  });

  final String id;
  final String label;

  /// `false` : simple déclaration (ex. maladie).
  final bool needsApproval;
}

enum LeaveStatus { pending, approved, rejected, cancelled, withdrawn }

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.start,
    required this.end,
    required this.days,
    required this.status,
    this.typeLabel,
    this.startHalf = false,
    this.endHalf = false,
    this.declared = false,
    this.comment,
    this.own = false,
    this.canDecide = false,
    this.canWithdraw = false,
    this.canCancel = false,
    this.advice,
  });

  final String id;
  final String employeeId;
  final String employeeName;

  /// `null` : type confidentiel, que l'utilisateur n'a pas à connaître.
  final String? typeLabel;
  final DateTime start;
  final DateTime end;

  /// Commence l'après-midi ; finit à midi.
  final bool startHalf;
  final bool endHalf;

  /// Calculés par le serveur.
  final double days;
  final LeaveStatus status;

  /// Enregistrée sans accord à demander.
  final bool declared;
  final String? comment;
  final bool own;

  /// Actions permises, décidées par le serveur.
  final bool canDecide;
  final bool canWithdraw;
  final bool canCancel;

  /// Seulement pour qui doit décider.
  final LeaveAdvice? advice;
}

/// Ce qu'il faut savoir avant de décider : des avertissements, pas des refus.
class LeaveAdvice {
  const LeaveAdvice({
    this.balanceInsufficient = false,
    this.hoursDeclared = false,
    this.monthClosed = false,
    this.absentCount = 0,
    this.absent = const <TeamAbsence>[],
  });

  final bool balanceInsufficient;
  final bool hoursDeclared;
  final bool monthClosed;

  /// Collègues absents ou en demande ; [absent] n'en liste que quelques-uns.
  final int absentCount;
  final List<TeamAbsence> absent;
}

class TeamAbsence {
  const TeamAbsence({
    required this.name,
    required this.start,
    required this.end,
    this.pending = false,
  });

  final String name;
  final DateTime start;
  final DateTime end;
  final bool pending;
}

enum LeaveEventType {
  submitted,
  declared,
  recorded,
  approved,
  rejected,
  withdrawn,
  cancelled,
}

class LeaveEvent {
  const LeaveEvent({
    required this.type,
    required this.at,
    this.by,
    this.comment,
  });

  final LeaveEventType type;
  final DateTime at;
  final String? by;
  final String? comment;
}

class LeaveDetails {
  const LeaveDetails({required this.request, required this.history});

  final LeaveRequest request;

  /// Du plus ancien au plus récent.
  final List<LeaveEvent> history;
}

enum LeaveIssueType {
  noCountedDay,
  tooOld,
  overlap,
  balanceInsufficient,
  hoursDeclared,

  /// Les heures de ce mois sont déjà clôturées.
  monthClosed,
}

/// [blocking] : l'envoi serait refusé ; sinon, simple avertissement.
class LeaveIssue {
  const LeaveIssue(this.type, {this.blocking = false});

  final LeaveIssueType type;
  final bool blocking;
}

/// Aperçu calculé par le serveur, selon les règles de l'entreprise.
class LeavePreview {
  const LeavePreview({
    required this.days,
    required this.immediate,
    this.balanceDays,
    this.balanceAfterDays,
    this.issues = const <LeaveIssue>[],
  });

  final double days;

  /// Enregistrée dès l'envoi, sans accord à attendre.
  final bool immediate;

  /// `null` : pas de solde pour ce type, ou solde d'un autre non visible.
  final double? balanceDays;
  final double? balanceAfterDays;
  final List<LeaveIssue> issues;

  bool get blocked => issues.any((LeaveIssue i) => i.blocking);
}

class LeaveRequestDraft {
  const LeaveRequestDraft({
    required this.typeId,
    required this.start,
    required this.end,
    this.startHalf = false,
    this.endHalf = false,
    this.employeeId,
  });

  final String typeId;
  final DateTime start;
  final DateTime end;
  final bool startHalf;
  final bool endHalf;

  /// Collaborateur pour qui l'on saisit ; `null` : soi-même.
  final String? employeeId;

  @override
  bool operator ==(Object other) =>
      other is LeaveRequestDraft &&
      other.typeId == typeId &&
      other.start == start &&
      other.end == end &&
      other.startHalf == startHalf &&
      other.endHalf == endHalf &&
      other.employeeId == employeeId;

  @override
  int get hashCode =>
      Object.hash(typeId, start, end, startHalf, endHalf, employeeId);
}
