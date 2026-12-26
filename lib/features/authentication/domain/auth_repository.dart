import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Contrat d'accès à l'authentification. Le backend est l'autorité unique :
/// aucune opération ne doit être simulée côté client.
///
/// Toutes les méthodes lèvent une `AppFailure` en cas d'échec.
abstract interface class AuthRepository {
  /// Le serveur ne garde rien entre deux étapes : la demande est renvoyée,
  /// complétée du [code] puis de l'entreprise choisie.
  Future<SignInResult> signIn({
    required String email,
    required String password,
    String? code,
    String? companyId,
  });

  /// Envoie (ou renvoie) un code de réinitialisation par e-mail.
  /// Ne révèle jamais si l'adresse existe.
  Future<void> requestPasswordReset({required String email});

  /// Vérifie le code et retourne un jeton de réinitialisation à usage unique.
  Future<String> verifyResetCode({required String email, required String code});

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  /// Invitation reçue par e-mail (collaborateur invité).
  Future<InvitationPreview> loadInvitation(String token);

  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  });

  /// [current] est inutile si le mot de passe actuel est provisoire.
  /// Retourne la session à jour ; les autres sessions du compte sont fermées.
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  });

  /// Redonne le mot de passe avant une action sensible (salaire, paie).
  Future<void> confirmPassword(String password);

  /// Envoie un code à l'adresse du compte, ou à [newEmail] qui la remplacera une
  /// fois le code saisi (mot de passe redemandé). Retourne l'adresse utilisée.
  Future<String> sendEmailCode({String? newEmail});

  Future<void> confirmEmail(String code);

  Future<void> signOut();

  /// Session conservée sur l'appareil, relue auprès du serveur (droits et
  /// abonnement à jour). `null` = personne n'est connecté.
  Future<AppSession?> restoreSession();
}

/// Réponse du serveur à une demande de connexion.
sealed class SignInResult {
  const SignInResult();
}

/// Session (profil et permissions) telle que décidée par le serveur.
class SignedIn extends SignInResult {
  const SignedIn(this.session);

  final AppSession session;
}

/// Mot de passe accepté ; il manque le code de la double authentification.
class SecondFactorRequired extends SignInResult {
  const SecondFactorRequired();
}

/// Compte rattaché à plusieurs entreprises.
class CompanyChoiceRequired extends SignInResult {
  const CompanyChoiceRequired(this.companies);

  final List<CompanyChoice> companies;
}

typedef CompanyChoice = ({String id, String name});

class InvitationPreview {
  const InvitationPreview({
    required this.companyName,
    required this.email,
    this.accountExists = false,
    this.legal,
  });

  final String companyName;
  final String email;

  /// L'invité a déjà un compte Jobely : son mot de passe actuel est demandé.
  final bool accountExists;

  /// Textes que l'invité déclare accepter, à renvoyer.
  final LegalVersions? legal;
}
