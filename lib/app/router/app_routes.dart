/// Chemins et noms de routes centralisés.
abstract final class AppRoutes {
  static const String startupPath = '/start';
  static const String startupName = 'startup';

  static const String welcomePath = '/welcome';
  static const String welcomeName = 'welcome';

  static const String loginPath = '/login';
  static const String loginName = 'login';

  static const String forgotPasswordPath = '/forgot-password';
  static const String forgotPasswordName = 'forgotPassword';

  static const String verifyCodePath = '/forgot-password/verify';
  static const String verifyCodeName = 'verifyCode';

  static const String resetPasswordPath = '/forgot-password/reset';
  static const String resetPasswordName = 'resetPassword';

  static const String passwordUpdatedPath = '/forgot-password/done';
  static const String passwordUpdatedName = 'passwordUpdated';

  static const String createCompanyPath = '/company/create';
  static const String createCompanyName = 'createCompany';

  static const String homePath = '/home';
  static const String homeName = 'home';

  static const String plansPath = '/subscription/plans';
  static const String plansName = 'plans';

  static const String trialActivatedPath = '/subscription/trial';
  static const String trialActivatedName = 'trialActivated';

  static const String paymentMethodPath = '/subscription/payment-method';
  static const String paymentMethodName = 'paymentMethod';

  static const String cardPaymentPath = '/subscription/card';
  static const String cardPaymentName = 'cardPayment';

  static const String paymentProcessingPath = '/subscription/processing';
  static const String paymentProcessingName = 'paymentProcessing';

  static const String subscriptionActivatedPath = '/subscription/activated';
  static const String subscriptionActivatedName = 'subscriptionActivated';

  static const String paymentFailedPath = '/subscription/failed';
  static const String paymentFailedName = 'paymentFailed';

  static const String inviteTeamPath = '/team/invite';
  static const String inviteTeamName = 'inviteTeam';

  static const String contactSalesPath = '/support/contact';
  static const String contactSalesName = 'contactSales';

  static const String activatePath = '/activate';
  static const String activateName = 'activate';

  static const String loginCodePath = '/login/code';
  static const String loginCodeName = 'loginCode';

  static const String loginCompanyPath = '/login/company';
  static const String loginCompanyName = 'loginCompany';

  static const String mfaPath = '/profile/two-step';
  static const String mfaName = 'twoStep';

  static const String mfaSetupPath = '/profile/two-step/setup';
  static const String mfaSetupName = 'twoStepSetup';

  static const String devicesPath = '/profile/devices';
  static const String devicesName = 'devices';

  static const String changePasswordPath = '/password/change';
  static const String changePasswordName = 'changePassword';

  static const String verifyEmailPath = '/email/verify';
  static const String verifyEmailName = 'verifyEmail';

  static const String changeEmailPath = '/email/change';
  static const String changeEmailName = 'changeEmail';

  static const String deleteAccountPath = '/profile/delete';
  static const String deleteAccountName = 'deleteAccount';

  static const String termsPath = '/terms';
  static const String termsName = 'terms';

  static const String privacyPath = '/privacy';
  static const String privacyName = 'privacy';

  static const String notificationsPath = '/notifications';
  static String notificationsLocation(String? open) =>
      open == null ? notificationsPath : '$notificationsPath?open=$open';
  static const String notificationsName = 'notifications';

  static const String notificationSettingsPath = '/notifications/settings';
  static const String notificationSettingsName = 'notificationSettings';

  static const String remindersPath = '/notifications/reminders';
  static const String remindersName = 'reminders';

  static const String hoursPath = '/hours';
  static const String hoursName = 'hours';

  static const String declareHoursPath = '/hours/declare';
  static const String declareHoursName = 'declareHours';
  static String declareHoursLocation(DateTime day) =>
      '/hours/declare?date=${day.toIso8601String().substring(0, 10)}';

  static const String hoursEntryPath = '/hours/entry/:id';
  static const String hoursEntryName = 'hoursEntry';
  static String hoursEntryLocation(String id) => '/hours/entry/$id';

  static const String correctHoursPath = '/hours/entry/:id/correct';
  static const String correctHoursName = 'correctHours';
  static String correctHoursLocation(String id) => '/hours/entry/$id/correct';

  static const String workCategoriesPath = '/hours/categories';
  static const String workCategoriesName = 'workCategories';

  static const String workCategoryPath = '/hours/categories/:id';
  static const String workCategoryName = 'workCategory';
  static String workCategoryLocation(String id) => '/hours/categories/$id';

  /// À la place de l'identifiant, pour une création.
  static const String newWorkCategory = 'new';

  static const String leavePath = '/leave';
  static const String leaveName = 'leave';

  static const String requestLeavePath = '/leave/request';
  static const String requestLeaveName = 'requestLeave';

  static const String leaveRequestPath = '/leave/request/:id';
  static const String leaveRequestName = 'leaveRequest';
  static String leaveRequestLocation(String id) => '/leave/request/$id';

  static const String leaveSettingsPath = '/leave/settings';
  static const String leaveSettingsName = 'leaveSettings';

  static const String leaveTypePath = '/leave/settings/types/:id';
  static const String leaveTypeName = 'leaveType';
  static String leaveTypeLocation(String id) => '/leave/settings/types/$id';

  /// Identifiant réservé à la création d'un type d'absence.
  static const String newLeaveType = 'new';

  static const String holidaysPath = '/leave/settings/holidays';
  static const String holidaysName = 'holidays';

  static const String yearEndPath = '/leave/settings/year-end';
  static const String yearEndName = 'yearEnd';

  static const String payrollPath = '/payroll';
  static const String payrollName = 'payroll';

  static const String compensationsPath = '/team/compensations';
  static const String compensationsName = 'compensations';

  static const String memberCompensationPath = '/team/compensations/:id';
  static const String memberCompensationName = 'memberCompensation';
  static String memberCompensationLocation(String id) =>
      '/team/compensations/$id';

  static const String newCompensationPath = '/team/compensations/:id/new';
  static const String newCompensationName = 'newCompensation';
  static String newCompensationLocation(String id) =>
      '/team/compensations/$id/new';

  static const String changeCompensationPath =
      '/team/compensations/:id/change/:item';
  static const String changeCompensationName = 'changeCompensation';
  static String changeCompensationLocation(String id, String item) =>
      '/team/compensations/$id/change/$item';

  static const String contributionsPath = '/team/contributions';
  static const String contributionsName = 'contributions';

  static const String newContributionPath = '/team/contributions/new';
  static const String newContributionName = 'newContribution';

  static const String changeContributionPath = '/team/contributions/:id/change';
  static const String changeContributionName = 'changeContribution';
  static String changeContributionLocation(String id) =>
      '/team/contributions/$id/change';

  static const String ownPayPath = '/payroll/mine/:month';
  static const String ownPayName = 'ownPay';
  static String ownPayLocation(DateTime month) =>
      '/payroll/mine/${_month(month)}';

  static const String payMonthPath = '/team/payroll';
  static const String payMonthName = 'payMonth';
  static String payMonthLocation([DateTime? month]) =>
      month == null ? payMonthPath : '$payMonthPath?month=${_month(month)}';

  static const String payrollSettingsPath = '/team/payroll/settings';
  static const String payrollSettingsName = 'payrollSettings';

  static const String paySheetPath = '/team/payroll/:month/:id';
  static const String paySheetName = 'paySheet';
  static String paySheetLocation(DateTime month, String id) =>
      '/team/payroll/${_month(month)}/$id';

  /// Mois dans une adresse : « 2026-11 ».
  static String _month(DateTime m) => m.toIso8601String().substring(0, 7);

  static const String profilePath = '/profile';
  static const String profileName = 'profile';

  static const String ownDataRequestsPath = '/profile/corrections';
  static const String ownDataRequestsName = 'ownDataRequests';

  static const String newDataRequestPath = '/profile/corrections/new/:field';
  static const String newDataRequestName = 'newDataRequest';
  static String newDataRequestLocation(String field) =>
      '/profile/corrections/new/$field';

  /// À la place d'une information de la fiche : demande libre.
  static const String otherData = 'other';

  static const String dataRequestsPath = '/team/data-requests';
  static const String dataRequestsName = 'dataRequests';

  static const String teamPath = '/team';
  static const String teamName = 'team';

  static const String teamLeavePath = '/team/leave';
  static const String teamLeaveName = 'teamLeave';

  static const String teamSchedulePath = '/team/schedule';
  static const String teamScheduleName = 'teamSchedule';

  static const String employeePath = '/team/member/:id';
  static const String employeeName = 'employee';
  static String employeeLocation(String id) => '/team/member/$id';

  static const String membersPath = '/team/members';
  static const String membersName = 'members';

  static const String formerMembersPath = '/team/members/former';
  static const String formerMembersName = 'formerMembers';

  static const String departurePath = '/team/member/:id/departure';
  static const String departureName = 'departure';
  static String departureLocation(String id) => '/team/member/$id/departure';

  static const String memberHoursPath = '/team/member/:id/hours';
  static const String memberHoursName = 'memberHours';
  static String memberHoursLocation(String id) => '/team/member/$id/hours';

  static const String memberLeavePath = '/team/member/:id/leave';
  static const String memberLeaveName = 'memberLeave';
  static String memberLeaveLocation(String id) => '/team/member/$id/leave';

  static const String requestLeaveForPath = '/team/member/:id/leave/new';
  static const String requestLeaveForName = 'requestLeaveFor';
  static String requestLeaveForLocation(String id) =>
      '/team/member/$id/leave/new';

  static const String declareForPath = '/team/member/:id/declare';
  static const String declareForName = 'declareFor';
  static String declareForLocation(String id) => '/team/member/$id/declare';

  static const String groupsPath = '/team/groups';
  static const String groupsName = 'groups';

  static const String groupPath = '/team/groups/:id';
  static const String groupName = 'group';
  static String groupLocation(String id) => '/team/groups/$id';

  /// À la place d'un identifiant : groupe à créer.
  static const String newGroup = 'new';

  static const String employeeRolesPath = '/team/member/:id/roles';
  static const String employeeRolesName = 'employeeRoles';
  static String employeeRolesLocation(String id) => '/team/member/$id/roles';

  static const String monthClosingPath = '/team/closing';
  static const String monthClosingName = 'monthClosing';

  static const String memberMonthPath = '/team/closing/:id';
  static const String memberMonthName = 'memberMonth';
  static String memberMonthLocation(String id) => '/team/closing/$id';

  static const String assistantPath = '/assistant';
  static const String assistantName = 'assistant';

  static const String rolesPath = '/admin/roles';
  static const String rolesName = 'roles';

  static const String roleTypePath = '/admin/roles/:id';
  static const String roleTypeName = 'roleType';
  static String roleTypeLocation(String id) => '/admin/roles/$id';

  /// À la place d'un identifiant : responsabilité à créer.
  static const String newRoleType = 'new';

  static const String settingsPath = '/admin/settings';
  static const String settingsName = 'settings';

  static const String subscriptionAdminPath = '/admin/subscription';
  static const String subscriptionAdminName = 'subscriptionAdmin';

  static const String companySecurityPath = '/admin/security';
  static const String companySecurityName = 'companySecurity';

  static const String auditPath = '/admin/audit';
  static const String auditName = 'audit';

  static const String restrictedPath = '/billing/restricted';
  static const String restrictedName = 'restricted';

  static const String devGalleryPath = '/dev/screens';
  static const String devGalleryName = 'devGallery';
}
