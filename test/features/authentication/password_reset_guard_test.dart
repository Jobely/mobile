import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

void main() {
  test('la vérification du code exige un e-mail', () {
    expect(
      passwordResetGuard(AppRoutes.verifyCodePath, const PasswordResetState()),
      AppRoutes.forgotPasswordPath,
    );
    expect(
      passwordResetGuard(
        AppRoutes.verifyCodePath,
        const PasswordResetState(email: 'a@b.co'),
      ),
      isNull,
    );
  });

  test('le nouveau mot de passe exige un jeton vérifié', () {
    expect(
      passwordResetGuard(
        AppRoutes.resetPasswordPath,
        const PasswordResetState(email: 'a@b.co'),
      ),
      AppRoutes.forgotPasswordPath,
    );
    expect(
      passwordResetGuard(
        AppRoutes.resetPasswordPath,
        const PasswordResetState(email: 'a@b.co', resetToken: 't'),
      ),
      isNull,
    );
  });
}
