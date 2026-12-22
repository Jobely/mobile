class ProfileOverview {
  const ProfileOverview({
    required this.displayName,
    required this.roleLabel,
    required this.twoFactorEnabled,
    required this.biometricEnabled,
    required this.connectedDevices,
    this.teamName,
  });

  final String displayName;
  final String roleLabel;
  final String? teamName;
  final bool twoFactorEnabled;
  final bool biometricEnabled;
  final int connectedDevices;
}
