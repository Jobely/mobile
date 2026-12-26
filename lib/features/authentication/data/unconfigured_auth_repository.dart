import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Implémentation temporaire tant que l'API d'authentification n'est pas définie.
/// Elle échoue explicitement : elle ne simule jamais un succès.
class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  static const AppFailure _failure = AppFailure(AppFailureType.notConfigured);

  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
    String? code,
    String? companyId,
  }) => Future<SignInResult>.error(_failure);

  @override
  Future<void> requestPasswordReset({required String email}) =>
      Future<void>.error(_failure);

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) => Future<String>.error(_failure);

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) => Future<void>.error(_failure);

  @override
  Future<InvitationPreview> loadInvitation(String token) =>
      Future<InvitationPreview>.error(_failure);

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) => Future<AppSession>.error(_failure);

  @override
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  }) => Future<AppSession>.error(_failure);

  @override
  Future<void> confirmPassword(String password) => Future<void>.error(_failure);

  @override
  Future<String> sendEmailCode({String? newEmail}) =>
      Future<String>.error(_failure);

  @override
  Future<void> confirmEmail(String code) => Future<void>.error(_failure);

  @override
  Future<void> signOut() => Future<void>.error(_failure);

  @override
  Future<AppSession?> restoreSession() async => null;
}
