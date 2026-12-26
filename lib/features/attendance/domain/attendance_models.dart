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

/// Catégorie de travail créée par l'entreprise, choisie en déclarant ses heures.
class WorkCategory {
  const WorkCategory({
    required this.id,
    required this.name,
    this.isActive = true,
  });

  /// Règle du serveur : une au moins, trois au plus par déclaration.
  static const int maxPerEntry = 3;

  final String id;
  final String name;

  /// Désactivée : reste dans l'historique, n'est plus proposée.
  final bool isActive;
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
    this.endsNextDay = false,
    this.cancelled = false,
    this.version = 1,
    this.own = true,
    this.editable = false,
    this.canConfirm = false,
    this.canContest = false,
    this.onBehalfOf = false,
    this.submittedBy,
    this.reason,
    this.categories = const <WorkCategory>[],
    this.project,
    this.comment,
  });

  final String id;

  /// Jour de début.
  final DateTime date;
  final LocalTime start;
  final LocalTime end;
  final bool endsNextDay;
  final int breakMinutes;

  /// Durée calculée par le serveur (0 si la déclaration est annulée).
  final int durationMinutes;
  final TimesheetStatus status;

  /// Ramenée à 0 h avec un motif : la plage d'origine reste lisible.
  final bool cancelled;

  /// Version affichée, renvoyée au serveur pour ne rien écraser.
  final int version;

  /// Heures de l'utilisateur connecté.
  final bool own;

  /// Décidés par le serveur : état, mois clôturé et permissions.
  final bool editable;
  final bool canConfirm;
  final bool canContest;

  /// Saisie par une autre personne, qui en a donné le motif.
  final bool onBehalfOf;
  final String? submittedBy;
  final String? reason;

  /// Avec les noms qu'elles portaient à la déclaration.
  final List<WorkCategory> categories;

  /// Texte libre des anciennes déclarations, remplacé par les catégories.
  final String? project;
  final String? comment;

  /// Renvoyée par le chef d'équipe : le collaborateur doit répondre.
  bool get needsAnswer =>
      status == TimesheetStatus.disputed ||
      status == TimesheetStatus.correctionRequested;

  /// Ses propres heures encore modifiables se corrigent, sans se les renvoyer.
  bool get canSendBack => canContest && !(own && editable);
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

enum TimesheetEventType {
  submitted,
  confirmed,
  disputed,
  correctionRequested,
  corrected,
  maintained,
  commented,
  closed,
  reopened,
}

/// Une étape de l'historique, avec les heures telles qu'elles étaient alors.
class TimesheetEvent {
  const TimesheetEvent({
    required this.type,
    required this.at,
    required this.date,
    required this.start,
    required this.end,
    required this.endsNextDay,
    required this.durationMinutes,
    this.cancelled = false,
    this.onBehalfOf = false,
    this.categories = const <WorkCategory>[],
    this.by,
    this.comment,
  });

  final TimesheetEventType type;
  final DateTime at;
  final DateTime date;
  final LocalTime start;
  final LocalTime end;
  final bool endsNextDay;
  final int durationMinutes;
  final bool cancelled;
  final bool onBehalfOf;
  final List<WorkCategory> categories;
  final String? by;
  final String? comment;
}

class TimesheetDetails {
  const TimesheetDetails({
    required this.entry,
    required this.employeeId,
    required this.employeeName,
    required this.history,
  });

  final TimesheetEntry entry;
  final String employeeId;
  final String employeeName;

  /// Du plus ancien au plus récent.
  final List<TimesheetEvent> history;
}

enum TimesheetIssue { tooLong, breakTooLong }

/// Saisie utilisateur. La durée officielle est calculée côté serveur ;
/// la validation locale ne sert qu'à éviter un aller-retour inutile.
class TimesheetDraft {
  const TimesheetDraft({
    required this.date,
    required this.start,
    required this.end,
    this.breakMinutes = 0,
    this.categories = const <WorkCategory>[],
    this.project,
    this.comment,
  });

  /// Règles du serveur, reprises ici pour guider la saisie.
  static const int maxDaysBack = 31;
  static const int maxSpanMinutes = 16 * 60;

  /// Ni jour à venir, ni oubli trop ancien.
  static bool canDeclareOn(DateTime day, {DateTime? now}) {
    final DateTime n = now ?? DateTime.now();
    final DateTime date = DateTime(day.year, day.month, day.day);
    return !date.isAfter(DateTime(n.year, n.month, n.day)) &&
        !date.isBefore(DateTime(n.year, n.month, n.day - maxDaysBack));
  }

  final DateTime date;
  final LocalTime start;
  final LocalTime end;
  final int breakMinutes;
  final List<WorkCategory> categories;
  final String? project;
  final String? comment;

  /// Travail de nuit : une fin avant le début (ou égale) est celle du lendemain.
  bool get endsNextDay => end.compareTo(start) <= 0;

  int get _span =>
      end.minutesOfDay - start.minutesOfDay + (endsNextDay ? 24 * 60 : 0);

  /// Estimation affichée avant l'envoi (jamais envoyée comme valeur officielle).
  int get estimatedMinutes => (_span - breakMinutes).clamp(0, 24 * 60);

  List<TimesheetIssue> validate() => <TimesheetIssue>[
    if (_span > maxSpanMinutes)
      TimesheetIssue.tooLong
    else if (breakMinutes >= _span)
      TimesheetIssue.breakTooLong,
  ];
}

/// Saisie pour un collaborateur : le motif reste visible de tous.
typedef OnBehalf = ({String employeeId, String reason});

/// Renvoi au collaborateur : une erreur à rectifier, ou un désaccord auquel il
/// répond en corrigeant ou en maintenant ses heures.
enum SendBackKind { correction, dispute }

/// Ce qui attend l'utilisateur connecté.
class HoursTodo {
  const HoursTodo({required this.toReview, required this.toAnswer});

  /// Déclarations à contrôler.
  final int toReview;

  /// Ses déclarations renvoyées par le chef d'équipe, à traiter.
  final List<({String id, DateTime date})> toAnswer;
}
