import 'package:jobely/core/domain/local_time.dart';

/// États d'une déclaration d'heures. La déclaration initiale n'est jamais effacée.
enum TimesheetStatus {
  submitted,
  confirmed,
  disputed,
  correctionRequested,
  corrected,
  closed,
}

class TimesheetEntry {
  const TimesheetEntry({
    required this.id,
    required this.date,
    required this.start,
    required this.end,
    required this.breakMinutes,
    required this.durationMinutes,
    required this.status,
    this.project,
    this.comment,
  });

  final String id;
  final DateTime date;
  final LocalTime start;
  final LocalTime end;
  final int breakMinutes;

  /// Durée calculée par le serveur.
  final int durationMinutes;
  final TimesheetStatus status;
  final String? project;
  final String? comment;
}

class WeekHours {
  const WeekHours({
    required this.weekStart,
    required this.weekEnd,
    required this.declaredMinutes,
    required this.entries,
  });

  final DateTime weekStart;
  final DateTime weekEnd;
  final int declaredMinutes;
  final List<TimesheetEntry> entries;
}

enum TimesheetIssue { endBeforeStart, breakTooLong }

/// Saisie utilisateur. La durée officielle est calculée côté serveur ;
/// la validation locale ne sert qu'à éviter un aller-retour inutile.
class TimesheetDraft {
  const TimesheetDraft({
    required this.date,
    required this.start,
    required this.end,
    this.breakMinutes = 0,
    this.project,
    this.comment,
  });

  final DateTime date;
  final LocalTime start;
  final LocalTime end;
  final int breakMinutes;
  final String? project;
  final String? comment;

  /// Estimation affichée avant l'envoi (jamais envoyée comme valeur officielle).
  int get estimatedMinutes =>
      (end.minutesOfDay - start.minutesOfDay - breakMinutes).clamp(0, 24 * 60);

  List<TimesheetIssue> validate() {
    final List<TimesheetIssue> issues = <TimesheetIssue>[];
    final int span = end.minutesOfDay - start.minutesOfDay;
    if (span <= 0) {
      issues.add(TimesheetIssue.endBeforeStart);
    } else if (breakMinutes > span) {
      issues.add(TimesheetIssue.breakTooLong);
    }
    return issues;
  }
}

/// Contestation d'une déclaration par le responsable.
class DisputeDetails {
  const DisputeDetails({
    required this.entry,
    required this.managerComment,
    required this.commentedAt,
    this.managerRoleLabel,
  });

  final TimesheetEntry entry;
  final String managerComment;
  final DateTime commentedAt;
  final String? managerRoleLabel;
}
