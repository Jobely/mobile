import 'package:jobely/features/security/domain/security_models.dart';

/// Un code est celui de l'application d'authentification, ou un code de secours.
abstract interface class SecurityRepository {
  /// Mot de passe redemandé, comme pour toute modification ci-dessous.
  Future<MfaSetup> startMfa();

  /// Active la protection. Renvoie les codes de secours, montrés une seule fois.
  Future<List<String>> confirmMfa(String code);

  Future<void> disableMfa(String code);

  /// Les anciens codes de secours ne fonctionnent plus.
  Future<List<String>> renewRecoveryCodes(String code);

  Future<DeviceOverview> loadDevices();

  Future<void> disconnectDevice(String id);

  Future<void> disconnectOtherDevices();

  /// Propriétaire seulement.
  Future<CompanySecurity> loadCompany();

  Future<CompanySecurity> setPolicy(MfaPolicy policy);

  /// Téléphone et codes de secours perdus : la personne se reconnecte avec son
  /// mot de passe seul.
  Future<void> resetMember(String employeeId);
}
