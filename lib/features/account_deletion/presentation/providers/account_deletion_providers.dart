import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/account_deletion/data/unconfigured_account_deletion_repository.dart';
import 'package:jobely/features/account_deletion/domain/account_deletion.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

final Provider<AccountDeletionRepository> accountDeletionRepositoryProvider =
    Provider<AccountDeletionRepository>(
      (Ref ref) => const UnconfiguredAccountDeletionRepository(),
    );

final FutureProvider<AccountDeletion> accountDeletionProvider =
    FutureProvider.autoDispose<AccountDeletion>(
      (Ref ref) => ref.read(accountDeletionRepositoryProvider).load(),
      retry: noRetry,
    );

class AccountDeletionController extends AsyncActionNotifier {
  /// [shown] : ce que l'écran a annoncé. Si les effets ont changé depuis, rien
  /// n'est supprimé et l'écran se relit.
  Future<bool> request(AccountDeletion shown) async {
    final AccountDeletionRepository repository = ref.read(
      accountDeletionRepositoryProvider,
    );
    final SessionNotifier session = ref.read(sessionProvider.notifier);
    DateTime? plannedAt;
    final bool? ok = await run<bool>(() async {
      if ((await repository.load()).withCompany != shown.withCompany) {
        throw const AppFailure(AppFailureType.deletionChanged);
      }
      plannedAt = await repository.request();
      return true;
    });
    final DateTime? at = plannedAt;
    if ((ok ?? false) && at == null) {
      session.signOut(); // plus de compte : rien à relire
      return true;
    }
    if (at != null) session.companyDeletion((at: at, mine: true));
    if (ref.mounted) ref.invalidate(accountDeletionProvider);
    return ok ?? false;
  }

  Future<bool> cancel() async {
    final SessionNotifier session = ref.read(sessionProvider.notifier);
    final bool? ok = await run<bool>(() async {
      await ref.read(accountDeletionRepositoryProvider).cancel();
      return true;
    });
    if (ok ?? false) session.companyDeletion(null);
    if (ref.mounted) ref.invalidate(accountDeletionProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<AccountDeletionController, void>
accountDeletionControllerProvider =
    AsyncNotifierProvider.autoDispose<AccountDeletionController, void>(
      AccountDeletionController.new,
    );
