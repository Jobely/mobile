import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/domain/security_repository.dart';

class UnconfiguredSecurityRepository implements SecurityRepository {
  const UnconfiguredSecurityRepository();

  @override
  Future<MfaSetup> startMfa() => notConfigured();

  @override
  Future<List<String>> confirmMfa(String code) => notConfigured();

  @override
  Future<void> disableMfa(String code) => notConfigured();

  @override
  Future<List<String>> renewRecoveryCodes(String code) => notConfigured();

  @override
  Future<DeviceOverview> loadDevices() => notConfigured();

  @override
  Future<void> disconnectDevice(String id) => notConfigured();

  @override
  Future<void> disconnectOtherDevices() => notConfigured();

  @override
  Future<CompanySecurity> loadCompany() => notConfigured();

  @override
  Future<CompanySecurity> setPolicy(MfaPolicy policy) => notConfigured();

  @override
  Future<void> resetMember(String employeeId) => notConfigured();
}
