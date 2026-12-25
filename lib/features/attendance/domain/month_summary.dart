import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Un mois d'heures de l'entreprise, avant ou après sa clôture.
/// États et totaux viennent du serveur, qui décide seul si l'on peut clôturer.
class MonthSummary {
  const MonthSummary({
    required this.closed,
    required this.ended,
    required this.canClose,
    required this.canReopen,
    required this.totalMinutes,
    required this.pendingCount,
    required this.members,
    required this.pending,
    required this.history,
  });

  final bool closed;
  final bool ended;
  final bool canClose;
  final bool canReopen;

  /// Heures confirmées.
  final int totalMinutes;
  final int pendingCount;
  final List<MonthMember> members;

  /// Déclarations à confirmer, limitées aux plus anciennes.
  final List<MonthPending> pending;
  final List<MonthEvent> history;

  int get withoutHours => members.where((MonthMember m) => m.isEmpty).length;
}

class MonthMember {
  const MonthMember({
    required this.id,
    required this.name,
    required this.minutes,
    required this.pending,
  });

  final String id;
  final String name;
  final int minutes;
  final int pending;

  bool get isEmpty => minutes == 0 && pending == 0;
}

class MonthPending {
  const MonthPending({
    required this.id,
    required this.name,
    required this.date,
    required this.status,
  });

  final String id;
  final String name;
  final DateTime date;
  final TimesheetStatus status;
}

class MonthEvent {
  const MonthEvent({
    required this.reopened,
    required this.at,
    this.by,
    this.comment,
  });

  /// Rouvert ; sinon, clôturé.
  final bool reopened;
  final DateTime at;
  final String? by;
  final String? comment;
}
