import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/leave/data/unconfigured_leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

final Provider<LeaveRepository> leaveRepositoryProvider =
    Provider<LeaveRepository>((Ref ref) => const UnconfiguredLeaveRepository());

/// Soldes d'un collaborateur ; `null` : l'utilisateur connecté.
final FutureProviderFamily<LeaveAccount, String?> leaveAccountProvider =
    FutureProvider.autoDispose.family<LeaveAccount, String?>(
      (Ref ref, String? employeeId) =>
          ref.read(leaveRepositoryProvider).loadAccount(employeeId: employeeId),
      retry: noRetry,
    );

final FutureProvider<LeaveSettings> leaveSettingsProvider =
    FutureProvider.autoDispose<LeaveSettings>(
      (Ref ref) => ref.read(leaveRepositoryProvider).loadSettings(),
      retry: noRetry,
    );

final FutureProviderFamily<List<Holiday>, int> holidaysProvider = FutureProvider
    .autoDispose
    .family<List<Holiday>, int>(
      (Ref ref, int year) =>
          ref.read(leaveRepositoryProvider).loadHolidays(year),
      retry: noRetry,
    );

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

final FutureProvider<LeaveOverview> leaveOverviewProvider =
    FutureProvider.autoDispose<LeaveOverview>(
      (Ref ref) => ref.read(leaveRepositoryProvider).loadOverview(),
      retry: noRetry,
    );

final FutureProvider<List<LeaveType>> leaveTypesProvider =
    FutureProvider.autoDispose<List<LeaveType>>(
      (Ref ref) => ref.read(leaveRepositoryProvider).loadTypes(),
      retry: noRetry,
    );

final FutureProvider<List<LeaveApproval>> leaveApprovalsProvider =
    FutureProvider.autoDispose<List<LeaveApproval>>(
      (Ref ref) => ref.read(leaveRepositoryProvider).loadApprovals(),
      retry: noRetry,
    );

/// Aperçu serveur d'une demande (solde après demande, circuit de validation).
final FutureProviderFamily<LeavePreview, LeaveRequestDraft>
leavePreviewProvider = FutureProvider.autoDispose
    .family<LeavePreview, LeaveRequestDraft>(
      (Ref ref, LeaveRequestDraft draft) =>
          ref.read(leaveRepositoryProvider).preview(draft),
      retry: noRetry,
    );

class SubmitLeaveController extends AsyncActionNotifier {
  Future<bool> submit(LeaveRequestDraft draft) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(leaveRepositoryProvider).submit(draft);
      return true;
    });
    if (ok ?? false) ref.invalidate(leaveOverviewProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SubmitLeaveController, void>
submitLeaveControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitLeaveController, void>(
      SubmitLeaveController.new,
    );

class LeaveDecisionController extends AsyncActionNotifier {
  Future<bool> decide({
    required String requestId,
    required bool approve,
    String? reason,
  }) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(leaveRepositoryProvider)
          .decide(requestId: requestId, approve: approve, reason: reason);
      return true;
    });
    if (ok ?? false) ref.invalidate(leaveApprovalsProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<LeaveDecisionController, void>
leaveDecisionControllerProvider =
    AsyncNotifierProvider.autoDispose<LeaveDecisionController, void>(
      LeaveDecisionController.new,
    );
