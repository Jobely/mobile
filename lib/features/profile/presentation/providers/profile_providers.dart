import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/profile/data/unconfigured_profile_repository.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/domain/profile_repository.dart';

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>(
      (Ref ref) => const UnconfiguredProfileRepository(),
    );

final FutureProvider<ProfileOverview> profileProvider =
    FutureProvider.autoDispose<ProfileOverview>(
      (Ref ref) => ref.read(profileRepositoryProvider).loadProfile(),
      retry: noRetry,
    );

class SecuritySettingsController extends AsyncActionNotifier {
  Future<bool> setTwoFactor(bool enabled) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(profileRepositoryProvider).setTwoFactor(enabled: enabled);
      return true;
    });
    if (ok ?? false) ref.invalidate(profileProvider);
    return ok ?? false;
  }

  Future<bool> setBiometric(bool enabled) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(profileRepositoryProvider).setBiometric(enabled: enabled);
      return true;
    });
    if (ok ?? false) ref.invalidate(profileProvider);
    return ok ?? false;
  }

  Future<bool> exportData() async {
    final bool? ok = await run<bool>(() async {
      await ref.read(profileRepositoryProvider).requestDataExport();
      return true;
    });
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SecuritySettingsController, void>
securitySettingsControllerProvider =
    AsyncNotifierProvider.autoDispose<SecuritySettingsController, void>(
      SecuritySettingsController.new,
    );
