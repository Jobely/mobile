import 'package:jobely/features/session/domain/app_session.dart';

/// Contrat d'accès à l'authentification. Le backend est l'autorité unique :
/// aucune opération ne doit être simulée côté client.
///
/// Toutes les méthodes lèvent une `AppFailure` en cas d'échec.
abstract interface class AuthRepository {
  /// Retourne la session (profil et permissions) telle que décidée par le serveur.
  Future<AppSession> signIn({required String email, required String password});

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
    String? privacyPolicyVersion,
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

class InvitationPreview {
  const InvitationPreview({
    required this.companyName,
    required this.email,
    this.accountExists = false,
    this.privacyPolicyVersion,
  });

  final String companyName;
  final String email;

  /// L'invité a déjà un compte Jobely : son mot de passe actuel est demandé.
  final bool accountExists;

  /// Version de la politique que l'invité déclare avoir lue, à renvoyer.
  final String? privacyPolicyVersion;
}
