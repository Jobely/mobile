import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/payroll/data/unconfigured_contribution_repository.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/domain/contribution_repository.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

final Provider<ContributionRepository> contributionRepositoryProvider =
    Provider<ContributionRepository>(
      (Ref ref) => const UnconfiguredContributionRepository(),
    );

final FutureProvider<Contributions> contributionsProvider =
    FutureProvider.autoDispose<Contributions>(
      (Ref ref) => ref.read(contributionRepositoryProvider).load(),
      retry: noRetry,
    );

class ContributionController extends AsyncActionNotifier {
  /// Échec de la dernière action, pour redemander le mot de passe si besoin.
  Object? get failure => state.error;

  /// [id] à `null` : nouvelle cotisation.
  Future<bool> save(String? id, ContributionDraft draft) => _do(
    (ContributionRepository r) =>
        id == null ? r.create(draft) : r.change(id, draft),
  );

  Future<bool> end(String id, DateTime from) =>
      _do((ContributionRepository r) => r.end(id, from));

  Future<bool> _do(Future<void> Function(ContributionRepository) action) async {
    final bool? ok = await run<bool>(() async {
      await action(ref.read(contributionRepositoryProvider));
      return true;
    });
    if (!(ok ?? false)) return false;
    // Les paies non validées suivent les nouvelles règles.
    ref
      ..invalidate(contributionsProvider)
      ..invalidate(payMonthProvider)
      ..invalidate(paySheetProvider);
    return true;
  }
}

final AsyncNotifierProvider<ContributionController, void>
contributionControllerProvider =
    AsyncNotifierProvider.autoDispose<ContributionController, void>(
      ContributionController.new,
    );
