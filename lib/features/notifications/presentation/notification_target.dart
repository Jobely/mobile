import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';

/// Page à ouvrir. [tab] : page d'un onglet, qui remplace l'écran au lieu de
/// s'empiler. [permission] : droit nécessaire, parfois reçu depuis la connexion
/// (nouveau chef d'équipe, nouvelle responsabilité).
typedef NotificationTarget = ({String location, bool tab, String? permission});

extension NotificationTargets on AppNotification {
  /// `null` : rien de plus à montrer.
  NotificationTarget? get target {
    NotificationTarget? page(String? location, {String? permission}) =>
        location == null
        ? null
        : (location: location, tab: false, permission: permission);
    NotificationTarget tab(String location, String? permission) =>
        (location: location, tab: true, permission: permission);

    switch (kind) {
      case NotificationKind.hoursToReview:
        return tab(AppRoutes.teamPath, AppPermissions.attendanceReview);
      case NotificationKind.hoursEnteredForYou when count > 1:
      case NotificationKind.hoursChangedForYou when count > 1:
        return tab(AppRoutes.hoursPath, AppPermissions.attendanceView);
      case NotificationKind.hoursDisputed:
      case NotificationKind.hoursCorrectionRequested:
      case NotificationKind.hoursEnteredForYou:
      case NotificationKind.hoursChangedForYou:
        return page(_with(AppRoutes.hoursEntryLocation, subjectId));
      case NotificationKind.leaveRequested:
      case NotificationKind.leaveDeclared:
      case NotificationKind.leaveWithdrawn:
        return page(
          _with(AppRoutes.leaveRequestLocation, subjectId),
          permission: AppPermissions.leaveReview,
        );
      case NotificationKind.leaveApproved:
      case NotificationKind.leaveRejected:
      case NotificationKind.leaveCancelled:
      case NotificationKind.leaveEnteredForYou:
        return page(
          _with(AppRoutes.leaveRequestLocation, subjectId),
          permission: AppPermissions.leaveView,
        );
      case NotificationKind.payPrepared:
        return tab(
          AppRoutes.payMonthLocation(month),
          AppPermissions.payrollEstimateView,
        );
      case NotificationKind.payValidated:
      case NotificationKind.payPayout:
        return page(
          _with(AppRoutes.ownPayLocation, month),
          permission: AppPermissions.payrollView,
        );
      case NotificationKind.memberAssigned:
        return page(
          _with(AppRoutes.employeeLocation, personId),
          permission: AppPermissions.attendanceReview,
        );
      case NotificationKind.invitationAccepted:
      case NotificationKind.accountDeleted:
        return page(
          _with(AppRoutes.employeeLocation, personId),
          permission: AppPermissions.employeesView,
        );
      case NotificationKind.dataRequested:
        return page(
          AppRoutes.dataRequestsPath,
          permission: AppPermissions.dataRequestsManage,
        );
      case NotificationKind.dataAnswered:
        return page(AppRoutes.ownDataRequestsPath);
      case NotificationKind.remindHours:
        return tab(AppRoutes.hoursPath, AppPermissions.attendanceView);
      case NotificationKind.remindHoursReview:
        return tab(AppRoutes.teamPath, AppPermissions.attendanceReview);
      case NotificationKind.remindLeaveReview:
        return tab(AppRoutes.teamLeavePath, AppPermissions.leaveReview);
      case NotificationKind.remindMonth:
        return page(
          AppRoutes.monthClosingPath,
          permission: AppPermissions.attendanceClosePeriod,
        );
      case NotificationKind.newLogin:
        return page(AppRoutes.devicesPath);
      case NotificationKind.mfaRequired:
      case NotificationKind.mfaReset:
        return page(AppRoutes.mfaPath);
      // Pour en garder une copie à temps.
      case NotificationKind.companyDeletionPlanned:
        return tab(AppRoutes.profilePath, null);
      case NotificationKind.companyDeletionCancelled:
      case NotificationKind.managerChanged:
      case NotificationKind.roleGranted:
      case null:
        return null;
    }
  }
}

String? _with<T extends Object>(String Function(T) location, T? value) =>
    value == null ? null : location(value);
