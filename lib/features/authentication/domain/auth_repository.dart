/// Contrat d'accès à l'authentification. Le backend est l'autorité unique :
/// aucune opération ne doit être simulée côté client.
///
/// Toutes les méthodes lèvent une `AppFailure` en cas d'échec.
abstract interface class AuthRepository {
  Future<void> signIn({required String email, required String password});

  /// Envoie (ou renvoie) un code de réinitialisation par e-mail.
  /// Ne révèle jamais si l'adresse existe.
  Future<void> requestPasswordReset({required String email});

  /// Vérifie le code et retourne un jeton de réinitialisation à usage unique.
  Future<String> verifyResetCode({required String email, required String code});

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });
}
