import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Session courante (`null` = non connecté). Alimentée uniquement par les
/// réponses du serveur (connexion, activation de compte).
class SessionNotifier extends Notifier<AppSession?> {
  @override
  AppSession? build() => null;

  void signedIn(AppSession session) => state = session;

  void signOut() => state = null;

  /// Le serveur a vérifié l'adresse ; [email] si elle vient d'être corrigée.
  void emailVerified([String? email]) =>
      state = state?.copyWith(emailVerified: true, email: email);

  void mfaEnabled({required int recoveryCodesLeft}) => state = state?.copyWith(
    mfa: MfaStatus(enabled: true, recoveryCodesLeft: recoveryCodesLeft),
  );

  /// Suppression de l'entreprise demandée, ou annulée (`null`).
  void companyDeletion(CompanyDeletion? deletion) =>
      state = state?.copyWith(deletion: () => deletion);

  /// Le serveur a refusé une opération : la double authentification est
  /// devenue obligatoire depuis la connexion.
  void requireMfa() {
    final AppSession? session = state;
    if (session != null && !session.mfa.setupRequired) {
      state = session.copyWith(mfa: const MfaStatus(setupRequired: true));
    }
  }

  /// Le serveur a refusé une opération faute d'abonnement actif.
  void restrictBilling() {
    final AppSession? session = state;
    if (session != null && !session.billingRestricted) {
      state = session.copyWith(billingRestricted: true);
    }
  }
}

final NotifierProvider<SessionNotifier, AppSession?> sessionProvider =
    NotifierProvider<SessionNotifier, AppSession?>(SessionNotifier.new);

/// À observer par les états conservés en mémoire : ils repartent de zéro quand
/// l'utilisateur ou l'entreprise change (aucune donnée d'une autre entreprise).
final Provider<String?> sessionKeyProvider = Provider<String?>(
  (Ref ref) => ref.watch(sessionProvider.select((AppSession? s) => s?.key)),
);
