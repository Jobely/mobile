/// Clés de permissions (miroir des permissions backend).
/// Ne sert qu'à masquer/désactiver l'UI : le serveur vérifie toujours.
abstract final class AppPermissions {
  static const String employeesView = 'employees.view';
  static const String employeesCreate = 'employees.create';
  static const String employeesUpdate = 'employees.update';
  static const String employeesArchive = 'employees.archive';
  static const String attendanceView = 'attendance.view';
  static const String attendanceSubmit = 'attendance.submit';
  static const String attendanceReview = 'attendance.review';
  static const String attendanceContest = 'attendance.contest';
  static const String attendanceApprove = 'attendance.approve';
  static const String attendanceClosePeriod = 'attendance.close_period';

  /// Catégories de travail : propriétaire et RH.
  static const String projectsManage = 'projects.manage';
  static const String schedulesManage = 'schedules.manage';
  static const String leaveView = 'leave.view';
  static const String leaveRequest = 'leave.request';
  static const String leaveReview = 'leave.review';
  static const String leaveManageTypes = 'leave.manage_types';
  static const String leaveAdjustBalance = 'leave.adjust_balance';
  static const String compensationConfigure = 'compensation.configure';
  static const String payrollEstimateView = 'payroll.estimate.view';
  static const String payrollView = 'payroll.own.view';
  static const String payrollValidate = 'payroll.validate';
  static const String payrollExport = 'payroll.export';
  static const String paymentsTrack = 'payments.track.update';
  static const String reportsView = 'reports.view';
  static const String companySettingsManage = 'company.settings.manage';
  static const String organizationManage = 'organization.manage';
  static const String rolesAssign = 'roles.assign';
  /// Jobe, l'assistant : propriétaire, administrateur, RH, chefs d'équipe.
  static const String aiUse = 'ai.use';
  static const String auditView = 'audit.view';

  /// Demandes de rectification : propriétaire et RH.
  static const String dataRequestsManage = 'data_requests.manage';
  static const String rolesManage = 'roles.manage';
  static const String subscriptionsManage = 'subscriptions.manage';
}
