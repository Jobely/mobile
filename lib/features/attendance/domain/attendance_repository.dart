import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';

/// Les heures sont calculées et historisées par le serveur, qui refuse toute
/// opération sur une déclaration modifiée depuis son affichage.
abstract interface class AttendanceRepository {
  /// Ses propres heures, ou celles de [employeeId].
  Future<WeekHours> loadWeek(DateTime weekStart, {String? employeeId});

  /// Bornes incluses, 62 jours au plus.
  Future<WeekHours> loadRange(DateTime from, DateTime to, {String? employeeId});

  /// [onBehalf] : saisie pour un collaborateur, avec un motif obligatoire.
  Future<TimesheetEntry> submit(TimesheetDraft draft, {OnBehalf? onBehalf});

  /// Une déclaration et tout son historique.
  Future<TimesheetDetails> loadEntry(String entryId);

  /// Nouvelle version ; l'ancienne reste dans l'historique.
  Future<void> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  });

  /// Déclaration faite par erreur : ramenée à 0 h, jamais supprimée.
  Future<void> cancel(TimesheetEntry entry, {required String reason});

  /// Réponse à une contestation : les heures étaient justes.
  Future<void> maintain(TimesheetEntry entry, {required String reason});

  Future<void> confirm(TimesheetEntry entry);

  /// Rouvre la déclaration, sans jamais effacer l'original.
  Future<void> sendBack(
    TimesheetEntry entry, {
    required SendBackKind kind,
    required String reason,
  });

  Future<HoursTodo> loadTodo();

  /// Catégories de travail à choisir en déclarant ses heures.
  Future<List<WorkCategory>> loadCategories();

  /// Toutes, y compris désactivées : pour qui les gère.
  Future<List<WorkCategory>> loadAllCategories();

  Future<void> createCategory(String name);

  /// Les heures déjà déclarées gardent l'ancien nom.
  Future<void> updateCategory(WorkCategory before, WorkCategory after);

  /// Récapitulatif d'un mois ([month] : n'importe quel jour du mois).
  Future<MonthSummary> loadMonth(DateTime month);

  /// Toutes les heures d'un collaborateur sur ce mois.
  Future<WeekHours> loadMemberMonth(DateTime month, String employeeId);

  /// Fige tout le mois ; refusée s'il reste des heures à confirmer.
  Future<void> closeMonth(DateTime month);

  Future<void> reopenMonth(DateTime month, {required String reason});
}
