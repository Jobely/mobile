class LeaveType {
  const LeaveType({required this.id, required this.label});

  final String id;
  final String label;
}

enum LeaveStatus { pending, approved, rejected, cancelled }

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.typeLabel,
    required this.start,
    required this.end,
    required this.days,
    required this.status,
  });

  final String id;
  final String typeLabel;
  final DateTime start;
  final DateTime end;
  final int days;
  final LeaveStatus status;
}

class TeamAbsence {
  const TeamAbsence({
    required this.name,
    required this.start,
    required this.end,
  });

  final String name;
  final DateTime start;
  final DateTime end;
}

class LeaveOverview {
  const LeaveOverview({
    required this.balanceDays,
    required this.requests,
    required this.teamAbsences,
  });

  final int balanceDays;
  final List<LeaveRequest> requests;
  final List<TeamAbsence> teamAbsences;
}

enum ApprovalStepStatus { pending, upcoming, approved, rejected }

class ApprovalStep {
  const ApprovalStep({required this.label, required this.status});

  final String label;
  final ApprovalStepStatus status;
}

/// Aperçu calculé par le serveur (règles de congés du pays et de l'entreprise).
class LeavePreview {
  const LeavePreview({
    required this.days,
    required this.balanceBeforeDays,
    required this.balanceAfterDays,
    required this.chain,
  });

  final int days;
  final int balanceBeforeDays;
  final int balanceAfterDays;
  final List<ApprovalStep> chain;
}

class LeaveRequestDraft {
  const LeaveRequestDraft({
    required this.typeId,
    required this.start,
    required this.end,
  });

  final String typeId;
  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is LeaveRequestDraft &&
      other.typeId == typeId &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(typeId, start, end);
}

/// Demande à traiter par un responsable.
class LeaveApproval {
  const LeaveApproval({
    required this.id,
    required this.employeeName,
    required this.start,
    required this.end,
    required this.days,
    this.conflictNote,
  });

  final String id;
  final String employeeName;
  final DateTime start;
  final DateTime end;
  final int days;

  /// Ex. « Sara M. est déjà absente sur cette période » (calculé par le serveur).
  final String? conflictNote;
}
