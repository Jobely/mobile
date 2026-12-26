import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/authentication/data/unconfigured_auth_repository.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// À surcharger avec l'implémentation réelle (API) lorsqu'elle sera disponible.
final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) => const UnconfiguredAuthRepository());

/// Base commune des actions d'authentification.
abstract class AuthActionNotifier extends AsyncActionNotifier {}

/// Demande de connexion en cours, renvoyée au serveur à chaque étape. En mémoire
/// seulement, et libérée avec la page de connexion qui l'observe.
class SignInRequest {
  const SignInRequest({
    required this.email,
    required this.password,
    this.code,
    this.companies = const <CompanyChoice>[],
  });

  final String email;
  final String password;
  final String? code;
  final List<CompanyChoice> companies;
}

class SignInFlow extends Notifier<SignInRequest?> {
  @override
  SignInRequest? build() => null;

  void update(SignInRequest request) => state = request;
}

final NotifierProvider<SignInFlow, SignInRequest?> signInFlowProvider =
    NotifierProvider.autoDispose<SignInFlow, SignInRequest?>(SignInFlow.new);

/// Une étape de la connexion. `null` : échec.
class SignInController extends AuthActionNotifier {
  Future<SignInResult?> start({
    required String email,
    required String password,
  }) => _send(SignInRequest(email: email.trim(), password: password));

  Future<SignInResult?> withCode(String code) async {
    final SignInRequest? r = ref.read(signInFlowProvider);
    return r == null
        ? null
        : _send(
            SignInRequest(email: r.email, password: r.password, code: code),
          );
  }

  Future<SignInResult?> withCompany(String companyId) async {
    final SignInRequest? r = ref.read(signInFlowProvider);
    return r == null ? null : _send(r, companyId: companyId);
  }

  Future<SignInResult?> _send(SignInRequest r, {String? companyId}) async {
    final SignInFlow flow = ref.read(signInFlowProvider.notifier);
    final SignInResult? result = await run<SignInResult>(
      () => ref
          .read(authRepositoryProvider)
          .signIn(
            email: r.email,
            password: r.password,
            code: r.code,
            companyId: companyId,
          ),
    );
    if (!ref.mounted) return null;
    switch (result) {
      case null:
        break;
      case SignedIn(:final AppSession session):
        ref.read(sessionProvider.notifier).signedIn(session);
      case SecondFactorRequired():
        flow.update(r);
      case CompanyChoiceRequired(:final List<CompanyChoice> companies):
        flow.update(
          SignInRequest(
            email: r.email,
            password: r.password,
            code: r.code,
            companies: companies,
          ),
        );
    }
    return result;
  }
}

class ActivateAccountController extends AuthActionNotifier {
  Future<bool> submit({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) async {
    final AppSession? session = await run<AppSession>(
      () => ref
          .read(authRepositoryProvider)
          .activateAccount(
            token: token,
            password: password,
            legal: legal,
            code: code,
          ),
    );
    if (session == null) return false;
    ref.read(sessionProvider.notifier).signedIn(session);
    return true;
  }
}

class ChangePasswordController extends AuthActionNotifier {
  Future<bool> submit({required String newPassword, String? current}) async {
    final AppSession? session = await run<AppSession>(
      () => ref
          .read(authRepositoryProvider)
          .changePassword(newPassword: newPassword, current: current),
    );
    if (session == null) return false;
    ref.read(sessionProvider.notifier).signedIn(session);
    return true;
  }
}

class ConfirmPasswordController extends AuthActionNotifier {
  Future<bool> submit(String password) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(authRepositoryProvider).confirmPassword(password);
      return true;
    });
    return ok ?? false;
  }
}

/// Envoie le code de vérification. `null` : échec.
class SendEmailCodeController extends AuthActionNotifier {
  Future<String?> submit({String? newEmail}) async {
    final String? email = await run<String>(
      () => ref.read(authRepositoryProvider).sendEmailCode(newEmail: newEmail),
    );
    if (email != null) ref.read(emailCodeSentProvider.notifier).sent(email);
    return email;
  }
}

/// Dernier envoi : rouvrir la page reprend ce code au lieu d'en redemander un
/// (le serveur limite les envois).
class EmailCodeSent extends Notifier<({String email, DateTime at})?> {
  @override
  ({String email, DateTime at})? build() {
    ref.watch(sessionKeyProvider);
    return null;
  }

  void sent(String email) => state = (email: email, at: DateTime.now());

  /// Adresse d'un code encore utilisable.
  String? get recentEmail {
    final ({String email, DateTime at})? last = state;
    return last != null &&
            DateTime.now().difference(last.at) < AppDurations.emailCodeReuse
        ? last.email
        : null;
  }
}

final NotifierProvider<EmailCodeSent, ({String email, DateTime at})?>
emailCodeSentProvider =
    NotifierProvider<EmailCodeSent, ({String email, DateTime at})?>(
      EmailCodeSent.new,
    );

class ConfirmEmailController extends AuthActionNotifier {
  /// [email] : adresse à laquelle le code a été envoyé.
  Future<bool> submit(String code, {required String email}) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(authRepositoryProvider).confirmEmail(code);
      return true;
    });
    if (ok ?? false) ref.read(sessionProvider.notifier).emailVerified(email);
    return ok ?? false;
  }
}

class SignOutController extends AuthActionNotifier {
  /// La session locale est toujours effacée ; le serveur révoque les jetons.
  Future<void> submit() async {
    // Lu avant l'attente : aucun écran n'observe ce contrôleur, il peut être
    // libéré pendant l'appel.
    final SessionNotifier session = ref.read(sessionProvider.notifier);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      // Un échec réseau ne doit pas garder l'utilisateur connecté localement.
    }
    session.signOut();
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

final AsyncNotifierProvider<SignInController, void> signInControllerProvider =
    AsyncNotifierProvider.autoDispose<SignInController, void>(
      SignInController.new,
    );

/// Une par page : l'erreur d'une étape ne s'affiche pas sur la précédente.
final AsyncNotifierProvider<SignInController, void>
secondFactorControllerProvider =
    AsyncNotifierProvider.autoDispose<SignInController, void>(
      SignInController.new,
    );

final AsyncNotifierProvider<SignInController, void>
companyChoiceControllerProvider =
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

final AsyncNotifierProvider<ActivateAccountController, void>
activateAccountControllerProvider =
    AsyncNotifierProvider.autoDispose<ActivateAccountController, void>(
      ActivateAccountController.new,
    );

final AsyncNotifierProvider<ChangePasswordController, void>
changePasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ChangePasswordController, void>(
      ChangePasswordController.new,
    );

final AsyncNotifierProvider<ConfirmPasswordController, void>
confirmPasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ConfirmPasswordController, void>(
      ConfirmPasswordController.new,
    );

final AsyncNotifierProvider<SendEmailCodeController, void>
sendEmailCodeControllerProvider =
    AsyncNotifierProvider.autoDispose<SendEmailCodeController, void>(
      SendEmailCodeController.new,
    );

final AsyncNotifierProvider<ConfirmEmailController, void>
confirmEmailControllerProvider =
    AsyncNotifierProvider.autoDispose<ConfirmEmailController, void>(
      ConfirmEmailController.new,
    );

final AsyncNotifierProvider<SignOutController, void> signOutControllerProvider =
    AsyncNotifierProvider.autoDispose<SignOutController, void>(
      SignOutController.new,
    );

final FutureProviderFamily<InvitationPreview, String>
invitationPreviewProvider = FutureProvider.autoDispose
    .family<InvitationPreview, String>(
      (Ref ref, String token) =>
          ref.read(authRepositoryProvider).loadInvitation(token),
      retry: noRetry,
    );
