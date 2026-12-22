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
  });

  Future<void> signOut();
}

class InvitationPreview {
  const InvitationPreview({required this.companyName, required this.email});

  final String companyName;
  final String email;
}
