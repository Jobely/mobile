enum InvitationStatus { accepted, pending, expired }

class TeamInvitation {
  const TeamInvitation({
    required this.id,
    required this.email,
    required this.status,
    this.displayName,
  });

  final String id;
  final String email;
  final InvitationStatus status;
  final String? displayName;
}

/// Personne à inviter : sa fiche est créée avant l'envoi de l'invitation.
class InvitationDraft {
  const InvitationDraft({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.roleId,
    this.asLink = false,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String roleId;

  /// Lien à partager soi-même au lieu d'un e-mail.
  final bool asLink;
}

class InvitableRole {
  const InvitableRole({required this.id, required this.label});

  final String id;
  final String label;
}

/// Capacité de la formule et invitations existantes (source : serveur).
class InvitationOverview {
  const InvitationOverview({
    required this.usedSeats,
    required this.roles,
    required this.invitations,
    this.seatLimit,
    this.defaultRoleId,
  });

  final int usedSeats;

  /// `null` = illimité.
  final int? seatLimit;
  final List<InvitableRole> roles;
  final List<TeamInvitation> invitations;
  final String? defaultRoleId;

  bool get isFull => seatLimit != null && usedSeats >= seatLimit!;
}
