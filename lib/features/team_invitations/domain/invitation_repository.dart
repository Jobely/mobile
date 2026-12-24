import 'package:jobely/features/team_invitations/domain/invitation_models.dart';

/// Le serveur contrôle la limite de collaborateurs de la formule
/// (échec `planLimitReached`) et les rôles invitables.
abstract interface class InvitationRepository {
  Future<InvitationOverview> loadOverview();

  /// Renvoie le lien à partager, affiché une seule fois (`null` = e-mail envoyé).
  Future<String?> invite(InvitationDraft draft);
}
