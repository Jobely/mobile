import 'package:jobely/core/domain/money.dart';

/// Façons d'être rémunéré. Seule la rémunération à l'heure dépend des heures
/// déclarées ; un bénévole n'a pas de montant.
enum CompensationType {
  monthly('monthly_salary'),
  hourly('hourly'),
  daily('daily'),
  mission('per_mission'),
  fixed('fixed_contract'),
  stipend('stipend'),
  volunteer('volunteer');

  const CompensationType(this.code);

  final String code;

  static CompensationType parse(String code) =>
      values.firstWhere((CompensationType t) => t.code == code);
}

/// Un montant et sa date d'effet. Une version n'est jamais modifiée.
class CompensationVersion {
  const CompensationVersion({
    required this.effectiveFrom,
    this.amount,
    this.reason,
    this.by,
  });

  final DateTime effectiveFrom;

  /// `null` : bénévole.
  final Money? amount;
  final String? reason;
  final String? by;
}

class Compensation {
  const Compensation({
    required this.id,
    required this.type,
    required this.startsOn,
    required this.history,
    this.label,
    this.current,
    this.endedOn,
    this.neverApplied = false,
  });

  final String id;
  final CompensationType type;
  final String? label;
  final DateTime startsOn;

  /// Appliquée aujourd'hui ; `null` : pas encore commencée, ou terminée.
  final CompensationVersion? current;

  /// De la date d'effet la plus récente à la plus ancienne.
  final List<CompensationVersion> history;
  final DateTime? endedOn;

  /// Saisie par erreur, puis annulée.
  final bool neverApplied;

  /// Prochain montant déjà décidé, s'il y en a un.
  CompensationVersion? get next {
    CompensationVersion? next;
    for (final CompensationVersion v in history) {
      if (identical(v, current)) break;
      final bool later =
          current == null || v.effectiveFrom.isAfter(current!.effectiveFrom);
      if (later && v.effectiveFrom != next?.effectiveFrom) next = v;
    }
    return next;
  }
}

class MemberCompensation {
  const MemberCompensation({
    required this.employeeId,
    required this.name,
    required this.currency,
    required this.canEdit,
    required this.items,
  });

  final String employeeId;
  final String name;
  final String currency;

  /// Faux pour sa propre rémunération, sauf le propriétaire.
  final bool canEdit;
  final List<Compensation> items;
}

/// Vue d'ensemble : jamais de montant.
class MemberPay {
  const MemberPay({
    required this.employeeId,
    required this.name,
    required this.types,
    this.jobTitle,
  });

  final String employeeId;
  final String name;
  final String? jobTitle;

  /// Vide : rien n'est encore défini.
  final List<CompensationType> types;
}

class CompensationDraft {
  const CompensationDraft({
    required this.type,
    required this.effectiveFrom,
    this.amount,
    this.label,
    this.reason,
  });

  final CompensationType type;
  final DateTime effectiveFrom;

  /// Décimal exact, dans la devise de l'entreprise (« 150000 », « 12.50 »).
  final String? amount;
  final String? label;
  final String? reason;
}
