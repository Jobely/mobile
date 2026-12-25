class ProfileOverview {
  const ProfileOverview({
    required this.displayName,
    required this.roleLabel,
    this.biometricEnabled,
    this.teamName,
  });

  final String displayName;
  final String roleLabel;
  final String? teamName;

  /// `null` = réglage pas encore disponible sur le serveur (ligne masquée).
  final bool? biometricEnabled;
}
