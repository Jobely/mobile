import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/security/data/unconfigured_security_repository.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/domain/security_repository.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

final Provider<SecurityRepository> securityRepositoryProvider =
    Provider<SecurityRepository>(
      (Ref ref) => const UnconfiguredSecurityRepository(),
    );

/// Relu à chaque ouverture : la protection a pu changer depuis un autre appareil,
/// ou être réinitialisée par l'entreprise.
final FutureProvider<MfaStatus> mfaStatusProvider =
    FutureProvider.autoDispose<MfaStatus>((Ref ref) async {
      final AppSession? session = await ref
          .read(authRepositoryProvider)
          .restoreSession();
      if (session == null) {
        throw const AppFailure(AppFailureType.sessionExpired);
      }
      if (ref.mounted) ref.read(sessionProvider.notifier).signedIn(session);
      return session.mfa;
    }, retry: noRetry);

final FutureProvider<DeviceOverview> devicesProvider =
    FutureProvider.autoDispose<DeviceOverview>(
      (Ref ref) => ref.read(securityRepositoryProvider).loadDevices(),
      retry: noRetry,
    );

final FutureProvider<CompanySecurity> companySecurityProvider =
    FutureProvider.autoDispose<CompanySecurity>(
      (Ref ref) => ref.read(securityRepositoryProvider).loadCompany(),
      retry: noRetry,
    );

class SecurityController extends AsyncActionNotifier {
  SecurityRepository get _repository => ref.read(securityRepositoryProvider);

  Future<MfaSetup?> startMfa() => run(_repository.startMfa);

  Future<List<String>?> confirmMfa(String code) =>
      run(() => _repository.confirmMfa(code));

  Future<List<String>?> renewRecoveryCodes(String code) =>
      run(() => _repository.renewRecoveryCodes(code));

  Future<bool> disableMfa(String code) =>
      _done(() => _repository.disableMfa(code));

  /// [id] `null` : tous les autres appareils.
  Future<bool> disconnect(String? id) => _done(
    () => id == null
        ? _repository.disconnectOtherDevices()
        : _repository.disconnectDevice(id),
  );

  Future<bool> setPolicy(MfaPolicy policy) =>
      _done(() => _repository.setPolicy(policy));

  Future<bool> resetMember(String employeeId) =>
      _done(() => _repository.resetMember(employeeId));

  Future<bool> _done(Future<void> Function() action) async =>
      await run<bool>(() async {
        await action();
        return true;
      }) ??
      false;
}

final AsyncNotifierProvider<SecurityController, void>
securityControllerProvider =
    AsyncNotifierProvider.autoDispose<SecurityController, void>(
      SecurityController.new,
    );
