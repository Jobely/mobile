import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/authentication/data/unconfigured_auth_repository.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';

/// À surcharger avec l'implémentation réelle (API) lorsqu'elle sera disponible.
final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) => const UnconfiguredAuthRepository());

/// Base commune : exécute une action asynchrone et expose chargement / erreur.
abstract class AuthActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<T?> run<T>(Future<T> Function() action) async {
    state = const AsyncLoading<void>();
    T? result;
    state = await AsyncValue.guard<void>(() async {
      result = await action();
    });
    return state.hasError ? null : result;
  }
}

class SignInController extends AuthActionNotifier {
  Future<bool> submit({required String email, required String password}) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: email.trim(), password: password);
      return true;
    });
    return ok ?? false;
  }
}

class RequestResetController extends AuthActionNotifier {
  Future<bool> submit(String email) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: email.trim());
      ref.read(passwordResetFlowProvider.notifier).start(email.trim());
      return true;
    });
    return ok ?? false;
  }
}

class VerifyCodeController extends AuthActionNotifier {
  Future<bool> submit(String code) async {
    final String? email = ref.read(passwordResetFlowProvider).email;
    if (email == null) return false;
    final String? token = await run<String>(
      () => ref
          .read(authRepositoryProvider)
          .verifyResetCode(email: email, code: code),
    );
    if (token == null) return false;
    ref.read(passwordResetFlowProvider.notifier).codeVerified(token);
    return true;
  }
}

class ResetPasswordController extends AuthActionNotifier {
  Future<bool> submit(String newPassword) async {
    final String? token = ref.read(passwordResetFlowProvider).resetToken;
    if (token == null) return false;
    final bool? ok = await run<bool>(() async {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(resetToken: token, newPassword: newPassword);
      return true;
    });
    if (ok ?? false) ref.read(passwordResetFlowProvider.notifier).clear();
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SignInController, void>
    signInControllerProvider =
    AsyncNotifierProvider.autoDispose<SignInController, void>(
  SignInController.new,
);

final AsyncNotifierProvider<RequestResetController, void>
    requestResetControllerProvider =
    AsyncNotifierProvider.autoDispose<RequestResetController, void>(
  RequestResetController.new,
);

final AsyncNotifierProvider<VerifyCodeController, void>
    verifyCodeControllerProvider =
    AsyncNotifierProvider.autoDispose<VerifyCodeController, void>(
  VerifyCodeController.new,
);

final AsyncNotifierProvider<ResetPasswordController, void>
    resetPasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ResetPasswordController, void>(
  ResetPasswordController.new,
);

/// État du parcours de réinitialisation, conservé en mémoire uniquement
/// (le jeton n'est jamais persisté ni journalisé).
class PasswordResetState {
  const PasswordResetState({this.email, this.resetToken});

  final String? email;
  final String? resetToken;
}

class PasswordResetFlow extends Notifier<PasswordResetState> {
  @override
  PasswordResetState build() => const PasswordResetState();

  void start(String email) => state = PasswordResetState(email: email);

  void codeVerified(String token) =>
      state = PasswordResetState(email: state.email, resetToken: token);

  void clear() => state = const PasswordResetState();
}

final NotifierProvider<PasswordResetFlow, PasswordResetState>
    passwordResetFlowProvider =
    NotifierProvider<PasswordResetFlow, PasswordResetState>(
  PasswordResetFlow.new,
);
