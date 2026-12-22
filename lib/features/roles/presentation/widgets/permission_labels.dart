import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/constants/app_permissions.dart';

/// Libellé lisible d'une permission ; la clé brute sert de repli.
String permissionLabel(AppLocalizations l10n, String key) => switch (key) {
  AppPermissions.employeesView => l10n.permEmployeesView,
  AppPermissions.employeesCreate => l10n.permEmployeesCreate,
  AppPermissions.employeesUpdate => l10n.permEmployeesUpdate,
  AppPermissions.employeesArchive => l10n.permEmployeesArchive,
  AppPermissions.attendanceView => l10n.permAttendanceView,
  AppPermissions.attendanceSubmit => l10n.permAttendanceSubmit,
  AppPermissions.attendanceReview => l10n.permAttendanceReview,
  AppPermissions.attendanceApprove => l10n.permAttendanceApprove,
  AppPermissions.schedulesManage => l10n.permSchedulesManage,
  AppPermissions.leaveView => l10n.permLeaveView,
  AppPermissions.leaveRequest => l10n.permLeaveRequest,
  AppPermissions.leaveReview => l10n.permLeaveReview,
  AppPermissions.payrollView => l10n.permPayrollView,
  AppPermissions.payrollCalculate => l10n.permPayrollCalculate,
  AppPermissions.payrollValidate => l10n.permPayrollValidate,
  AppPermissions.payrollManage => l10n.permPayrollManage,
  AppPermissions.payrollExport => l10n.permPayrollExport,
  AppPermissions.reportsView => l10n.permReportsView,
  AppPermissions.organizationManage => l10n.permOrganizationManage,
  AppPermissions.rolesManage => l10n.permRolesManage,
  AppPermissions.subscriptionsManage => l10n.permSubscriptionsManage,
  _ => key,
};

/// Permissions dont la modification est signalée comme sensible.
bool isSensitivePermission(String key) => key.startsWith('payroll.');
