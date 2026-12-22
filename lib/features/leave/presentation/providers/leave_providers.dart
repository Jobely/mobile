import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/leave/data/unconfigured_leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';

final Provider<LeaveRepository> leaveRepositoryProvider =
    Provider<LeaveRepository>((Ref ref) => const UnconfiguredLeaveRepository());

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
