import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/widgets/app_pending_page.dart';
import 'package:jobely/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/login_page.dart';
import 'package:jobely/features/authentication/presentation/pages/password_updated_page.dart';
import 'package:jobely/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_code_page.dart';
import 'package:jobely/features/authentication/presentation/pages/welcome_page.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

/// Redirection du parcours de réinitialisation : on ne peut pas atteindre une
/// étape sans avoir validé la précédente.
String? passwordResetGuard(String location, PasswordResetState flow) {
  if (location == AppRoutes.verifyCodePath && flow.email == null) {
    return AppRoutes.forgotPasswordPath;
  }
  if (location == AppRoutes.resetPasswordPath && flow.resetToken == null) {
    return AppRoutes.forgotPasswordPath;
  }
  return null;
}

/// Les routes des autres modules seront ajoutées ici, avec garde de session
/// et de permissions.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.welcomePath,
    redirect: (BuildContext context, GoRouterState state) =>
        passwordResetGuard(
      state.matchedLocation,
      ref.read(passwordResetFlowProvider),
    ),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.welcomePath,
        name: AppRoutes.welcomeName,
        builder: (BuildContext c, GoRouterState s) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.loginPath,
        name: AppRoutes.loginName,
        builder: (BuildContext c, GoRouterState s) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPasswordPath,
        name: AppRoutes.forgotPasswordName,
        builder: (BuildContext c, GoRouterState s) =>
            const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyCodePath,
        name: AppRoutes.verifyCodeName,
        builder: (BuildContext c, GoRouterState s) => const VerifyCodePage(),
      ),
      GoRoute(
        path: AppRoutes.resetPasswordPath,
        name: AppRoutes.resetPasswordName,
        builder: (BuildContext c, GoRouterState s) =>
            const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.passwordUpdatedPath,
        name: AppRoutes.passwordUpdatedName,
        builder: (BuildContext c, GoRouterState s) =>
            const PasswordUpdatedPage(),
      ),
      // Modules suivants (écrans 7+ de la maquette) : en attente.
      GoRoute(
        path: AppRoutes.createCompanyPath,
        name: AppRoutes.createCompanyName,
        builder: (BuildContext c, GoRouterState s) => const AppPendingPage(),
      ),
      GoRoute(
        path: AppRoutes.homePath,
        name: AppRoutes.homeName,
        builder: (BuildContext c, GoRouterState s) => const AppPendingPage(),
      ),
    ],
  );
});
