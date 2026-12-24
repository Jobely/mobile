class ProfileOverview {
  const ProfileOverview({
    required this.displayName,
    required this.roleLabel,
    this.twoFactorEnabled,
    this.biometricEnabled,
    this.connectedDevices,
    this.teamName,
  });

  final String displayName;
  final String roleLabel;
  final String? teamName;

  /// `null` = réglage pas encore disponible sur le serveur (ligne masquée).
  final bool? twoFactorEnabled;
  final bool? biometricEnabled;
  final int? connectedDevices;
}
