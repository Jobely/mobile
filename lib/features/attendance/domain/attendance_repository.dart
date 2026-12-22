import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Les heures sont calculées et historisées par le serveur.
abstract interface class AttendanceRepository {
  Future<WeekHours> loadWeek(DateTime weekStart);

  Future<TimesheetEntry> submit(TimesheetDraft draft);

  Future<DisputeDetails> loadDispute(String entryId);

  /// Réponse à une contestation, avec éventuellement une version corrigée.
  Future<void> respondToDispute({
    required String entryId,
    required String response,
    TimesheetDraft? correction,
  });
}
