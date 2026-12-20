import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure});

  final AppFailure? failure;
  int signInCalls = 0;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    if (failure != null) throw failure!;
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
}
