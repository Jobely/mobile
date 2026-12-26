import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure});

  final AppFailure? failure;
  int signInCalls = 0;

  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
    String? code,
    String? companyId,
  }) async {
    signInCalls++;
    if (failure != null) throw failure!;
    return const SignedIn(
      AppSession(userId: 'u1', displayName: 'Amina K.', firstName: 'Amina'),
    );
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    if (failure != null) throw failure!;
  }

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) async {
    if (failure != null) throw failure!;
    return 'token';
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    if (failure != null) throw failure!;
  }

  @override
  Future<InvitationPreview> loadInvitation(String token) async {
    if (failure != null) throw failure!;
    return const InvitationPreview(
      companyName: 'Entreprise Démo',
      email: 'amina@entreprise.com',
    );
  }

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) async {
    if (failure != null) throw failure!;
    return const AppSession(
      userId: 'u1',
      displayName: 'Amina K.',
      firstName: 'Amina',
    );
  }

  @override
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  }) async {
    if (failure != null) throw failure!;
    return const AppSession(
      userId: 'u1',
      displayName: 'Amina K.',
      firstName: 'Amina',
    );
  }

  @override
  Future<void> confirmPassword(String password) async {
    if (failure != null) throw failure!;
  }

  @override
  Future<String> sendEmailCode({String? newEmail}) async {
    if (failure != null) throw failure!;
    return newEmail ?? 'amina@entreprise.com';
  }

  @override
  Future<void> confirmEmail(String code) async {
    if (failure != null) throw failure!;
  }

  AppSession? restored;

  @override
  Future<AppSession?> restoreSession() async {
    if (failure != null) throw failure!;
    return restored;
  }

  @override
  Future<void> signOut() async {}
}
