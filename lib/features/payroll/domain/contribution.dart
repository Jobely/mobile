import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';

/// Une cotisation compte en pourcentage ou en montant fixe, jamais les deux.
enum ContributionMode { percent, fixed }

/// Règles décidées par l'entreprise à partir d'un mois. Jamais modifiées : un
/// changement ajoute une version.
class ContributionVersion {
  const ContributionVersion({
    required this.from,
    required this.name,
    required this.mode,
    required this.types,
    this.employee,
    this.employer,
    this.ceiling,
    this.includeBonuses = false,
    this.excluded = const <PersonRef>[],
    this.by,
  });

  final DateTime from;
  final String name;
  final ContributionMode mode;

  /// Décimal exact de l'API : pourcentage ou montant, selon [mode].
  final String? employee;
  final String? employer;

  /// Montant mensuel au-delà duquel rien n'est dû.
  final Money? ceiling;
  final List<CompensationType> types;
  final bool includeBonuses;
  final List<PersonRef> excluded;
  final String? by;
}

class Contribution {
  const Contribution({
    required this.id,
    required this.history,
    this.current,
    this.endedFrom,
    this.neverApplied = false,
  });

  final String id;

  /// Appliquée ce mois-ci ; `null` : pas encore commencée, ou arrêtée.
  final ContributionVersion? current;

  /// De la date d'effet la plus récente à la plus ancienne.
  final List<ContributionVersion> history;

  /// Premier mois où elle ne s'applique plus.
  final DateTime? endedFrom;

  /// Saisie par erreur, puis annulée.
  final bool neverApplied;

  DateTime get startsOn => history.last.from;

  /// Prochain changement déjà décidé, s'il y en a un.
  ContributionVersion? get next {
    ContributionVersion? next;
    for (final ContributionVersion v in history) {
      if (identical(v, current)) break;
      if (_applies(v) && v.from != next?.from) next = v;
    }
    return next;
  }

  /// Règles à montrer : actuelles, sinon prochaines, sinon dernières appliquées.
  ContributionVersion get shown =>
      current ??
      (isStoppedAt(DateTime.now()) ? null : next) ??
      history.where(_applies).firstOrNull ??
      history.first;

  bool isStoppedAt(DateTime now) =>
      neverApplied || !(endedFrom?.isAfter(now) ?? true);

  bool _applies(ContributionVersion v) =>
      endedFrom == null || v.from.isBefore(endedFrom!);
}

class Contributions {
  const Contributions({required this.currency, required this.items});

  final String currency;
  final List<Contribution> items;
}

/// Règles complètes à partir de [from].
class ContributionDraft {
  const ContributionDraft({
    required this.name,
    required this.mode,
    required this.types,
    required this.includeBonuses,
    required this.excluded,
    required this.from,
    this.employee,
    this.employer,
    this.ceiling,
  });

  final String name;
  final ContributionMode mode;
  final String? employee;
  final String? employer;
  final String? ceiling;
  final List<CompensationType> types;
  final bool includeBonuses;

  /// Identifiants des personnes non concernées.
  final List<String> excluded;
  final DateTime from;
}
