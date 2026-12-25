import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Les heures sont calculées et historisées par le serveur.
abstract interface class AttendanceRepository {
  Future<WeekHours> loadWeek(DateTime weekStart);

  Future<TimesheetEntry> submit(TimesheetDraft draft);

  /// Une déclaration et tout son historique.
  Future<TimesheetDetails> loadEntry(String entryId);

  /// Nouvelle version ; refusée si [entry] a changé entre-temps.
  Future<void> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  });

  /// Déclaration faite par erreur : ramenée à 0 h, jamais supprimée.
  Future<void> cancel(TimesheetEntry entry, {required String reason});

  Future<DisputeDetails> loadDispute(String entryId);

  /// Réponse à une contestation, avec éventuellement une version corrigée.
  Future<void> respondToDispute({
    required String entryId,
    required String response,
    TimesheetDraft? correction,
  });
}
