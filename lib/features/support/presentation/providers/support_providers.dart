import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/support/data/unconfigured_support_repository.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';

final Provider<SupportRepository> supportRepositoryProvider =
    Provider<SupportRepository>(
      (Ref ref) => const UnconfiguredSupportRepository(),
    );

final FutureProvider<ContactInfo> contactInfoProvider =
    FutureProvider.autoDispose<ContactInfo>(
      (Ref ref) => ref.read(supportRepositoryProvider).loadContactInfo(),
      retry: noRetry,
    );

class SendContactController extends AsyncActionNotifier {
  Future<bool> send(ContactMessage message) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(supportRepositoryProvider).sendMessage(message);
      return true;
    });
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SendContactController, void>
sendContactControllerProvider =
    AsyncNotifierProvider.autoDispose<SendContactController, void>(
      SendContactController.new,
    );
