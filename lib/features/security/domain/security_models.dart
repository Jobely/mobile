/// À ajouter à une application d'authentification ; jamais conservé.
class MfaSetup {
  const MfaSetup({required this.secret, required this.uri});

  /// À recopier à la main si l'application ne s'ouvre pas.
  final String secret;

  /// Adresse `otpauth://`, ouverte sur ce téléphone ou montrée en QR code.
  final Uri uri;
}

class UserDevice {
  const UserDevice({
    required this.id,
    required this.since,
    required this.lastSeenAt,
    this.label,
    this.company,
    this.isCurrent = false,
  });

  final String id;

  /// Modèle annoncé par l'appareil ; `null` : inconnu.
  final String? label;
  final String? company;
  final DateTime since;
  final DateTime lastSeenAt;
  final bool isCurrent;
}

enum LoginOutcome {
  success('login'),
  passwordRefused('password_failed'),
  codeRefused('code_failed');

  const LoginOutcome(this.code);

  final String code;
}

class LoginEvent {
  const LoginEvent({
    required this.id,
    required this.outcome,
    required this.at,
    this.label,
    this.ip,
  });

  final String id;
  final LoginOutcome outcome;
  final DateTime at;
  final String? label;
  final String? ip;
}

class DeviceOverview {
  const DeviceOverview({required this.devices, required this.logins});

  final List<UserDevice> devices;
  final List<LoginEvent> logins;
}

/// À qui l'entreprise demande la double authentification.
enum MfaPolicy {
  /// Conseillée, jamais exigée.
  off,

  /// Propriétaire, responsables paie et finance.
  sensitive,
  all,
}

class MemberSecurity {
  const MemberSecurity({
    required this.id,
    required this.name,
    required this.enabled,
    this.deadline,
    this.isOwner = false,
  });

  final String id;
  final String name;
  final bool enabled;
  final DateTime? deadline;
  final bool isOwner;
}

class CompanySecurity {
  const CompanySecurity({required this.policy, required this.members});

  final MfaPolicy policy;
  final List<MemberSecurity> members;
}
