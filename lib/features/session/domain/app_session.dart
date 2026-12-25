import 'package:jobely/core/constants/app_permissions.dart';

/// Profil de navigation, déduit des permissions (jamais du seul rôle affiché).
enum NavProfile { employee, manager, finance, admin }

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
    this.billingRestricted = false,
    this.passwordChangeRequired = false,
  });

  final String userId;
  final String displayName;
  final String firstName;
  final String roleLabel;
  final String companyId;
  final String? teamName;
  final Set<String> permissions;

  /// Abonnement en défaut de paiement : accès restreint progressivement.
  final bool billingRestricted;

  /// Mot de passe provisoire : le serveur refuse tout sauf son changement.
  final bool passwordChangeRequired;

  /// Change quand l'utilisateur ou l'entreprise change (jamais aux rafraîchissements).
  String get key => '$companyId/$userId';

  bool can(String permission) => permissions.contains(permission);

  NavProfile get navProfile {
    if (can(AppPermissions.rolesManage) ||
        can(AppPermissions.subscriptionsManage)) {
      return NavProfile.admin;
    }
    if (can(AppPermissions.payrollEstimateView)) return NavProfile.finance;
    if (can(AppPermissions.attendanceReview) ||
        can(AppPermissions.leaveReview)) {
      return NavProfile.manager;
    }
    return NavProfile.employee;
  }

  AppSession copyWith({Set<String>? permissions, bool? billingRestricted}) =>
      AppSession(
        userId: userId,
        displayName: displayName,
        firstName: firstName,
        roleLabel: roleLabel,
        companyId: companyId,
        teamName: teamName,
        permissions: permissions ?? this.permissions,
        billingRestricted: billingRestricted ?? this.billingRestricted,
        passwordChangeRequired: passwordChangeRequired,
      );
}
