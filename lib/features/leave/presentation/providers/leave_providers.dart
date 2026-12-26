import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/leave/data/unconfigured_leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

final Provider<LeaveRepository> leaveRepositoryProvider =
    Provider<LeaveRepository>((Ref ref) => const UnconfiguredLeaveRepository());

/// Change après chaque opération : soldes, listes et compteurs se rechargent.
class LeaveRevision extends Notifier<int> {
  @override
  int build() {
    // Les noms fournis par Jobely changent avec la langue du téléphone.
    ref.listen(appLanguageProvider, (_, _) => bump());
    return 0;
  }

  void bump() => state++;
}

final NotifierProvider<LeaveRevision, int> leaveRevisionProvider =
    NotifierProvider<LeaveRevision, int>(LeaveRevision.new);

/// Soldes d'un collaborateur ; `null` : l'utilisateur connecté.
final FutureProviderFamily<LeaveAccount, String?> leaveAccountProvider =
    FutureProvider.autoDispose.family<LeaveAccount, String?>((
      Ref ref,
      String? employeeId,
    ) {
      ref.watch(leaveRevisionProvider);
      return ref
          .read(leaveRepositoryProvider)
          .loadAccount(employeeId: employeeId);
    }, retry: noRetry);

final FutureProvider<LeaveSettings> leaveSettingsProvider =
    FutureProvider.autoDispose<LeaveSettings>((Ref ref) {
      ref.watch(appLanguageProvider);
      return ref.read(leaveRepositoryProvider).loadSettings();
    }, retry: noRetry);

final FutureProviderFamily<List<Holiday>, int> holidaysProvider = FutureProvider
    .autoDispose
    .family<List<Holiday>, int>(
      (Ref ref, int year) =>
          ref.read(leaveRepositoryProvider).loadHolidays(year),
      retry: noRetry,
    );

/// Fin d'année ; `keepDays` : maximum à garder, pour voir ce qui dépasse.
typedef YearEndQuery = ({int year, double? keepDays});

final FutureProviderFamily<List<YearEndType>, YearEndQuery> yearEndProvider =
    FutureProvider.autoDispose.family<List<YearEndType>, YearEndQuery>((
      Ref ref,
      YearEndQuery q,
    ) {
      ref.watch(appLanguageProvider);
      return ref
          .read(leaveRepositoryProvider)
          .loadYearEnd(q.year, keepDays: q.keepDays);
    }, retry: noRetry);

/// Organisation des congés et correction des soldes.
class LeaveSetupController extends AsyncActionNotifier {
  LeaveRepository get _repository => ref.read(leaveRepositoryProvider);

  Future<bool> saveWorkingDays(List<int> days) =>
      _do(() => _repository.saveWorkingDays(days), leaveSettingsProvider);

  /// [before] est `null` pour une création.
  Future<bool> saveType(LeaveTypeRules? before, LeaveTypeRules after) => _do(
    () => before == null
        ? _repository.createType(after)
        : _repository.updateType(before, after),
    leaveSettingsProvider,
  );

  Future<bool> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  }) => _do(
    () => _repository.addHoliday(date: date, name: name, halfDay: halfDay),
    holidaysProvider,
  );

  Future<bool> removeHoliday(String id) =>
      _do(() => _repository.removeHoliday(id), holidaysProvider);

  Future<bool> adjust(LeaveAdjustment adjustment) =>
      _do(() => _repository.adjustBalance(adjustment), leaveAccountProvider);

  Future<bool> limitCarryOver(CarryOverLimit limit) =>
      _do(() => _repository.limitCarryOver(limit), yearEndProvider);

  Future<bool> _do(
    Future<void> Function() action,
    ProviderOrFamily changed,
  ) async {
    final bool ok =
        await run<bool>(() async {
          await action();
          return true;
        }) ??
        false;
    if (ok) ref.invalidate(changed);
    return ok;
  }
}

final AsyncNotifierProvider<LeaveSetupController, void>
leaveSetupControllerProvider =
    AsyncNotifierProvider.autoDispose<LeaveSetupController, void>(
      LeaveSetupController.new,
    );

final FutureProvider<List<LeaveType>> leaveTypesProvider =
    FutureProvider.autoDispose<List<LeaveType>>((Ref ref) {
      ref.watch(appLanguageProvider);
      return ref.read(leaveRepositoryProvider).loadTypes();
    }, retry: noRetry);

/// Demandes d'un collaborateur ; `null` : l'utilisateur connecté.
final FutureProviderFamily<List<LeaveRequest>, String?> leaveRequestsProvider =
    FutureProvider.autoDispose.family<List<LeaveRequest>, String?>((
      Ref ref,
      String? employeeId,
    ) {
      ref.watch(leaveRevisionProvider);
      return ref
          .read(leaveRepositoryProvider)
          .loadRequests(employeeId: employeeId);
    }, retry: noRetry);

final FutureProviderFamily<LeaveDetails, String> leaveRequestProvider =
    FutureProvider.autoDispose.family<LeaveDetails, String>((
      Ref ref,
      String id,
    ) {
      ref.watch(leaveRevisionProvider);
      return ref.read(leaveRepositoryProvider).loadRequest(id);
    }, retry: noRetry);

final FutureProvider<List<LeaveRequest>> leaveToDecideProvider =
    FutureProvider.autoDispose<List<LeaveRequest>>((Ref ref) {
      ref.watch(leaveRevisionProvider);
      return ref.read(leaveRepositoryProvider).loadToDecide();
    }, retry: noRetry);

final FutureProvider<int> leaveTodoProvider = FutureProvider.autoDispose<int>((
  Ref ref,
) {
  ref.watch(leaveRevisionProvider);
  return ref.read(leaveRepositoryProvider).countToDecide();
}, retry: noRetry);

/// Absences de l'équipe sur les 30 prochains jours.
final FutureProvider<List<LeaveRequest>> teamAbsencesProvider =
    FutureProvider.autoDispose<List<LeaveRequest>>((Ref ref) {
      ref.watch(leaveRevisionProvider);
      final DateTime now = DateTime.now();
      return ref
          .read(leaveRepositoryProvider)
          .loadAbsences(
            DateTime(now.year, now.month, now.day),
            DateTime(now.year, now.month, now.day + 30),
          );
    }, retry: noRetry);

/// Aperçu serveur d'une demande : jours décomptés, solde, avertissements.
final FutureProviderFamily<LeavePreview, LeaveRequestDraft>
leavePreviewProvider = FutureProvider.autoDispose
    .family<LeavePreview, LeaveRequestDraft>(
      (Ref ref, LeaveRequestDraft draft) =>
          ref.read(leaveRepositoryProvider).preview(draft),
      retry: noRetry,
    );

/// Demander, décider, annuler.
class LeaveController extends AsyncActionNotifier {
  LeaveRepository get _repository => ref.read(leaveRepositoryProvider);

  Future<bool> submit(LeaveRequestDraft draft, {String? comment}) =>
      _do(() => _repository.submit(draft, comment: comment));

  Future<bool> approve(String id) => _do(() => _repository.approve(id));

  Future<bool> reject(String id, String reason) =>
      _do(() => _repository.reject(id, reason: reason));

  Future<bool> cancel(String id, {String? reason}) =>
      _do(() => _repository.cancel(id, reason: reason));

  Future<bool> _do(Future<void> Function() action) async {
    final bool ok =
        await run<bool>(() async {
          await action();
          return true;
        }) ??
        false;
    // Même après un refus : la demande a pu être traitée par quelqu'un d'autre.
    ref.read(leaveRevisionProvider.notifier).bump();
    return ok;
  }
}

final AsyncNotifierProvider<LeaveController, void> leaveControllerProvider =
    AsyncNotifierProvider.autoDispose<LeaveController, void>(
      LeaveController.new,
    );
