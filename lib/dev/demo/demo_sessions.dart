import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Sessions fictives (mode démo) pour parcourir chaque profil de navigation.
abstract final class DemoSessions {
  static const AppSession employee = AppSession(
    userId: 'demo-employee',
    displayName: 'Amina Koffi',
    firstName: 'Amina',
    roleLabel: 'Collaboratrice',
    teamName: 'Équipe Atelier',
    permissions: <String>{
      AppPermissions.attendanceView,
      AppPermissions.attendanceSubmit,
      AppPermissions.leaveView,
      AppPermissions.leaveRequest,
      AppPermissions.payrollView,
    },
  );

  static const AppSession manager = AppSession(
    userId: 'demo-manager',
    displayName: 'Marc Dupont',
    firstName: 'Marc',
    roleLabel: 'Chef d\'équipe',
    teamName: 'Équipe Atelier',
    permissions: <String>{
      AppPermissions.employeesView,
      AppPermissions.attendanceView,
      AppPermissions.attendanceSubmit,
      AppPermissions.attendanceReview,
      AppPermissions.schedulesManage,
      AppPermissions.leaveView,
      AppPermissions.leaveRequest,
      AppPermissions.leaveReview,
      AppPermissions.reportsView,
      AppPermissions.aiUse,
    },
  );

  static const AppSession finance = AppSession(
    userId: 'demo-finance',
    displayName: 'Sophie Laurent',
    firstName: 'Sophie',
    roleLabel: 'Responsable paie',
    permissions: <String>{
      AppPermissions.employeesView,
      AppPermissions.payrollEstimateView,
      AppPermissions.compensationConfigure,
      AppPermissions.payrollView,
      AppPermissions.payrollValidate,
      AppPermissions.payrollExport,
      AppPermissions.reportsView,
    },
  );

  static const AppSession admin = AppSession(
    userId: 'demo-admin',
    displayName: 'Jean Martin',
    firstName: 'Jean',
    roleLabel: 'Administrateur',
    permissions: <String>{
      AppPermissions.employeesView,
      AppPermissions.employeesCreate,
      AppPermissions.employeesUpdate,
      AppPermissions.organizationManage,
      AppPermissions.projectsManage,
      AppPermissions.rolesAssign,
      AppPermissions.auditView,
      AppPermissions.rolesManage,
      AppPermissions.subscriptionsManage,
      AppPermissions.reportsView,
      AppPermissions.aiUse,
    },
  );

  static AppSession forProfile(NavProfile profile) => switch (profile) {
    NavProfile.employee => employee,
    NavProfile.manager => manager,
    NavProfile.finance => finance,
    NavProfile.admin => admin,
  };
}

/// Session initiale du mode démo : collaboratrice déjà connectée.
class DemoSessionNotifier extends SessionNotifier {
  @override
  AppSession? build() => DemoSessions.employee;
}
