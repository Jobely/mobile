import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/payroll/data/unconfigured_compensation_repository.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/compensation_repository.dart';

final Provider<CompensationRepository> compensationRepositoryProvider =
    Provider<CompensationRepository>(
      (Ref ref) => const UnconfiguredCompensationRepository(),
    );

final FutureProvider<List<MemberPay>> membersPayProvider =
    FutureProvider.autoDispose<List<MemberPay>>(
      (Ref ref) => ref.read(compensationRepositoryProvider).loadMembers(),
      retry: noRetry,
    );

/// Choix des personnes non concernées par une cotisation.
final FutureProvider<List<PersonRef>> payPeopleProvider =
    FutureProvider.autoDispose<List<PersonRef>>(
      (Ref ref) async => <PersonRef>[
        for (final MemberPay m in await ref.watch(membersPayProvider.future))
          (id: m.employeeId, name: m.name),
      ],
      retry: noRetry,
    );

final FutureProviderFamily<MemberCompensation, String>
memberCompensationProvider = FutureProvider.autoDispose
    .family<MemberCompensation, String>(
      (Ref ref, String id) => ref.read(compensationRepositoryProvider).load(id),
      retry: noRetry,
    );

class CompensationController extends AsyncActionNotifier {
  CompensationRepository get _repository =>
      ref.read(compensationRepositoryProvider);

  /// Échec de la dernière action, pour redemander le mot de passe si besoin.
  Object? get failure => state.error;

  Future<bool> add(String employeeId, CompensationDraft draft) =>
      _do(employeeId, () => _repository.add(employeeId, draft));

  Future<bool> change(
    String employeeId,
    String id, {
    required String amount,
    required DateTime effectiveFrom,
    String? reason,
  }) => _do(
    employeeId,
    () => _repository.change(
      employeeId,
      id,
      amount: amount,
      effectiveFrom: effectiveFrom,
      reason: reason,
    ),
  );

  Future<bool> end(String employeeId, String id, DateTime? endedOn) =>
      _do(employeeId, () => _repository.end(employeeId, id, endedOn));

  Future<bool> _do(String employeeId, Future<void> Function() action) async {
    final bool? ok = await run<bool>(() async {
      await action();
      return true;
    });
    if (!(ok ?? false)) return false;
    ref
      ..invalidate(memberCompensationProvider(employeeId))
      ..invalidate(membersPayProvider);
    return true;
  }
}

final AsyncNotifierProvider<CompensationController, void>
compensationControllerProvider =
    AsyncNotifierProvider.autoDispose<CompensationController, void>(
      CompensationController.new,
    );
