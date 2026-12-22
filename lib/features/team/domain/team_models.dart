import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Déclaration d'un membre de l'équipe à contrôler. Aucune rémunération ici.
class TeamTimesheet {
  const TeamTimesheet({
    required this.memberId,
    required this.memberName,
    required this.entry,
    this.disputeReason,
  });

  final String memberId;
  final String memberName;
  final TimesheetEntry entry;

  /// Motif de contestation (la déclaration initiale reste conservée).
  final String? disputeReason;
}

class TeamOverview {
  const TeamOverview({
    required this.teamName,
    required this.pendingCount,
    required this.items,
  });

  final String teamName;
  final int pendingCount;
  final List<TeamTimesheet> items;
}

class EmployeeFile {
  const EmployeeFile({
    required this.id,
    required this.name,
    required this.jobTitle,
    required this.teamName,
    required this.managerName,
    required this.contractLabel,
    required this.arrivalDate,
    required this.email,
    required this.monthMinutes,
    required this.leaveBalanceDays,
    required this.disputedCount,
  });

  final String id;
  final String name;
  final String jobTitle;
  final String teamName;
  final String managerName;
  final String contractLabel;
  final DateTime arrivalDate;
  final String email;
  final int monthMinutes;
  final int leaveBalanceDays;
  final int disputedCount;
}

enum ShiftKind { work, leave, off }

class ScheduleCell {
  const ScheduleCell({required this.kind, this.startHour, this.endHour});

  final ShiftKind kind;
  final int? startHour;
  final int? endHour;
}

class ScheduleRow {
  const ScheduleRow({required this.name, required this.cells});

  final String name;

  /// Une cellule par jour ouvré affiché.
  final List<ScheduleCell> cells;
}

class TeamSchedule {
  const TeamSchedule({
    required this.teamName,
    required this.weekStart,
    required this.weekEnd,
    required this.rows,
    required this.alerts,
  });

  final String teamName;
  final DateTime weekStart;
  final DateTime weekEnd;
  final List<ScheduleRow> rows;

  /// Alertes de couverture calculées par le serveur.
  final List<String> alerts;
}

class ReportAnomaly {
  const ReportAnomaly({required this.title, required this.needsReview});

  final String title;
  final bool needsReview;
}

class ReportsOverview {
  const ReportsOverview({
    required this.monthLabelDate,
    required this.validatedMinutes,
    required this.absenceDays,
    required this.weeklyMinutes,
    required this.anomalies,
  });

  final DateTime monthLabelDate;
  final int validatedMinutes;
  final int absenceDays;

  /// Heures validées par semaine du mois.
  final List<int> weeklyMinutes;
  final List<ReportAnomaly> anomalies;
}
