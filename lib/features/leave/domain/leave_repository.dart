import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

abstract interface class LeaveRepository {
  /// Soldes et mouvements ; sans [employeeId], ceux de l'utilisateur connecté.
  Future<LeaveAccount> loadAccount({String? employeeId});

  Future<void> adjustBalance(LeaveAdjustment adjustment);

  Future<LeaveSettings> loadSettings();

  Future<void> saveWorkingDays(List<int> days);

  Future<void> createType(LeaveTypeRules rules);

  Future<void> updateType(LeaveTypeRules before, LeaveTypeRules after);

  Future<List<Holiday>> loadHolidays(int year);

  Future<void> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  });

  Future<void> removeHoliday(String id);

  Future<List<LeaveType>> loadTypes();

  Future<LeavePreview> preview(LeaveRequestDraft draft);

  Future<void> submit(LeaveRequestDraft draft, {String? comment});

  /// Demandes d'un collaborateur ; sans [employeeId], celles de l'utilisateur.
  Future<List<LeaveRequest>> loadRequests({String? employeeId});

  Future<LeaveDetails> loadRequest(String id);

  /// Demandes que l'utilisateur peut accorder ou refuser.
  Future<List<LeaveRequest>> loadToDecide();

  Future<int> countToDecide();

  /// Absences accordées des collaborateurs encadrés, bornes incluses.
  Future<List<LeaveRequest>> loadAbsences(DateTime from, DateTime to);

  Future<void> approve(String id);

  /// Le motif est lu par le collaborateur.
  Future<void> reject(String id, {required String reason});

  /// Retirer une demande en attente, ou annuler une absence (motif exigé).
  Future<void> cancel(String id, {String? reason});

  /// Soldes au 31 décembre ; avec [keepDays], ce qui dépasse ce maximum.
  Future<List<YearEndType>> loadYearEnd(int year, {double? keepDays});

  /// Retire les jours au-delà du maximum choisi par l'entreprise.
  Future<void> limitCarryOver(CarryOverLimit limit);
}
