import 'package:jobely/core/domain/person_ref.dart';

enum HoursReminder { off, daily, weekly }

/// Rappels choisis par l'entreprise ; aucun au départ.
class ReminderSettings {
  const ReminderSettings({
    this.hours = HoursReminder.off,
    this.reviewAfterDays,
    this.closeDay,
    this.sendHour = 9,
    this.excluded = const <PersonRef>[],
  });

  final HoursReminder hours;

  /// Attente avant de relancer ceux qui valident ; `null` : jamais.
  final int? reviewAfterDays;

  /// Jour du mois où rappeler la clôture du mois précédent ; `null` : jamais.
  final int? closeDay;

  /// À l'heure de l'entreprise.
  final int sendHour;

  /// Sans rappel d'heures.
  final List<PersonRef> excluded;
}
