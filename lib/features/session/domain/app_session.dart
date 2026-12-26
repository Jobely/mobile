import 'package:jobely/core/constants/app_permissions.dart';

/// Profil de navigation, déduit des permissions (jamais du seul rôle affiché).
enum NavProfile { employee, manager, finance, admin }

/// Double authentification du compte.
class MfaStatus {
  const MfaStatus({
    this.enabled = false,
    this.recoveryCodesLeft = 0,
    this.deadline,
    this.setupRequired = false,
  });

  final bool enabled;
  final int recoveryCodesLeft;

  /// Date à partir de laquelle l'entreprise l'exige ; `null` : jamais, ou déjà active.
  final DateTime? deadline;

  /// Délai dépassé : le serveur refuse tout sauf l'activation.
  final bool setupRequired;
}

/// Suppression prévue de l'entreprise ; `mine` : demandée par cette personne,
/// seule à pouvoir l'annuler.
typedef CompanyDeletion = ({DateTime at, bool mine});

/// Session de l'utilisateur connecté. Les permissions viennent du serveur ;
/// elles ne servent ici qu'à masquer ou désactiver l'interface.
class AppSession {
  const AppSession({
    required this.userId,
    required this.displayName,
    required this.firstName,
    this.roleLabel = '',
    this.companyId = '',
    this.teamName,
    this.permissions = const <String>{},
    this.seesOthers = false,
    this.billingRestricted = false,
    this.passwordChangeRequired = false,
    this.email = '',
    this.emailVerified = true,
    this.mfa = const MfaStatus(),
    this.deletion,
  });

  final String userId;
  final String displayName;
  final String firstName;
  final String roleLabel;
  final String companyId;
  final String? teamName;
  final Set<String> permissions;

  /// Voit d'autres fiches que la sienne : chacun a « employees.view », mais le
  /// plus souvent pour lui-même seulement.
  final bool seesOthers;

  /// Abonnement en défaut de paiement : accès restreint progressivement.
  final bool billingRestricted;

  /// Mot de passe provisoire : le serveur refuse tout sauf son changement.
  final bool passwordChangeRequired;

  /// Adresse du compte.
  final String email;

  /// Sans adresse vérifiée, le serveur refuse d'envoyer des invitations par e-mail.
  final bool emailVerified;

  final MfaStatus mfa;

  final CompanyDeletion? deletion;

  /// Change quand l'utilisateur ou l'entreprise change (jamais aux rafraîchissements).
  String get key => '$companyId/$userId';

  bool can(String permission) => permissions.contains(permission);

  /// Seul le propriétaire a ces deux droits. Affichage seulement : le serveur
  /// vérifie le rôle.
  bool get isOwner =>
      can(AppPermissions.rolesManage) &&
      can(AppPermissions.subscriptionsManage);

  NavProfile get navProfile {
    if (can(AppPermissions.rolesManage) ||
        can(AppPermissions.subscriptionsManage)) {
      return NavProfile.admin;
    }
    if (can(AppPermissions.payrollEstimateView)) return NavProfile.finance;
    if (can(AppPermissions.attendanceReview) ||
        can(AppPermissions.leaveReview) ||
        can(AppPermissions.projectsManage) ||
        seesOthers) {
      return NavProfile.manager;
    }
    return NavProfile.employee;
  }

  AppSession copyWith({
    Set<String>? permissions,
    bool? billingRestricted,
    String? email,
    bool? emailVerified,
    MfaStatus? mfa,
    CompanyDeletion? Function()? deletion,
  }) => AppSession(
    userId: userId,
    displayName: displayName,
    firstName: firstName,
    roleLabel: roleLabel,
    companyId: companyId,
    teamName: teamName,
    permissions: permissions ?? this.permissions,
    seesOthers: seesOthers,
    billingRestricted: billingRestricted ?? this.billingRestricted,
    passwordChangeRequired: passwordChangeRequired,
    email: email ?? this.email,
    emailVerified: emailVerified ?? this.emailVerified,
    mfa: mfa ?? this.mfa,
    deletion: deletion == null ? this.deletion : deletion(),
  );
}
