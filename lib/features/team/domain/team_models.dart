import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Déclaration d'un membre de l'équipe à contrôler. Aucune rémunération ici.
class TeamTimesheet {
  const TeamTimesheet({
    required this.memberId,
    required this.memberName,
    required this.entry,
    this.lastComment,
  });

  final String memberId;
  final String memberName;
  final TimesheetEntry entry;

  /// Dernier échange : motif du renvoi ou réponse du collaborateur.
  final String? lastComment;
}

class TeamOverview {
  const TeamOverview({
    required this.pendingCount,
    required this.pending,
    required this.waiting,
  });

  /// Total à contrôler, même si [pending] n'en montre qu'une partie.
  final int pendingCount;
  final List<TeamTimesheet> pending;

  /// Renvoyées au collaborateur, en attente de sa réponse.
  final List<TeamTimesheet> waiting;

  /// Regroupées par personne, dans l'ordre où elles arrivent.
  static List<List<TeamTimesheet>> byMember(List<TeamTimesheet> items) {
    final Map<String, List<TeamTimesheet>> groups =
        <String, List<TeamTimesheet>>{};
    for (final TeamTimesheet t in items) {
      groups.putIfAbsent(t.memberId, () => <TeamTimesheet>[]).add(t);
    }
    return groups.values.toList();
  }
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.hasAccount,
    this.jobTitle,
  });

  final String id;
  final String name;
  final String? jobTitle;
  final bool hasAccount;
}

/// Fiche : un champ `null` est inconnu ou non autorisé, et n'est pas affiché.
class EmployeeFile {
  const EmployeeFile({
    required this.id,
    required this.name,
    this.jobTitle,
    this.teamName,
    this.groups = const <({String name, List<String> leaders})>[],
    this.contractLabel,
    this.arrivalDate,
    this.departed = false,
    this.departureDate,
    this.email,
    this.monthMinutes,
    this.leaveBalanceDays,
    this.disputedCount,
  });

  final String id;
  final String name;
  final String? jobTitle;
  final String? teamName;

  /// Groupes dont la personne fait partie, avec leurs chefs d'équipe.
  final List<({String name, List<String> leaders})> groups;
  final String? contractLabel;
  final DateTime? arrivalDate;

  /// Fiche archivée ; [departureDate] est `null` s'il n'avait pas commencé.
  final bool departed;
  final DateTime? departureDate;
  final String? email;
  final int? monthMinutes;
  final int? leaveBalanceDays;
  final int? disputedCount;
}

/// Effets d'un départ, calculés par le serveur avant de l'enregistrer.
class Departure {
  const Departure({
    required this.leftOn,
    required this.pendingRequests,
    required this.futureAbsences,
    required this.balances,
  });

  final DateTime? leftOn;

  /// Demandes en attente et absences prévues après : annulées.
  final int pendingRequests;
  final int futureAbsences;

  /// Soldes de congés à la date de départ ; vide si non autorisé.
  final List<({String name, double days})> balances;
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
