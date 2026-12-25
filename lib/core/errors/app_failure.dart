import 'package:jobely/app/localization/generated/app_localizations.dart';

enum AppFailureType {
  network,
  invalidCredentials,
  invalidCode,
  rateLimited,
  notConfigured,
  planLimitReached,
  forbidden,
  stepUpRequired,
  paymentDeclined,
  sessionExpired,
  emailUnavailable,
  invalidData,
  subscriptionInactive,
  multipleCompanies,
  signInAgain,
  alreadyOnPlan,
  planUnavailable,
  paymentUnavailable,
  paymentUnconfirmed,
  invitationInvalid,
  alreadyMember,
  emailNotSent,
  privacyPolicyChanged,
  currentPasswordInvalid,
  passwordChangeRequired,
  temporaryPasswordExpired,
  hoursOverlap,
  hoursChanged,
  hoursNotEditable,
  hoursPeriodClosed,
  monthPending,
  monthNotEnded,
  monthNotClosed,
  leaveOwnBalance,
  leaveBalance,
  leaveOverlap,
  leaveNotActionable,
  leaveOwnRequest,
  leaveTooOld,
  leaveNoCountedDay,
  leaveTypeNameTaken,
  holidayExists,
  hoursInFuture,
  hoursTooOld,
  hoursSelfReview,
  managerCycle,
  managerNoAccount,
  employeeNotFound,
  employeeArchived,
  unknown,
}

/// Échec métier ou technique, sans aucun détail interne exposable à l'utilisateur.
class AppFailure implements Exception {
  const AppFailure(this.type, {this.permission});

  final AppFailureType type;

  /// Permission manquante (type `forbidden`), affichée sur l'écran d'accès refusé.
  final String? permission;

  String message(AppLocalizations l10n) => switch (type) {
    AppFailureType.network => l10n.failureNetwork,
    AppFailureType.invalidCredentials => l10n.failureInvalidCredentials,
    AppFailureType.invalidCode => l10n.failureInvalidCode,
    AppFailureType.rateLimited => l10n.failureRateLimited,
    AppFailureType.notConfigured => l10n.failureNotConfigured,
    AppFailureType.planLimitReached => l10n.failurePlanLimitReached,
    AppFailureType.forbidden => l10n.failureForbidden,
    AppFailureType.stepUpRequired => l10n.failureStepUpRequired,
    AppFailureType.paymentDeclined => l10n.failurePaymentDeclined,
    AppFailureType.sessionExpired => l10n.failureSessionExpired,
    AppFailureType.emailUnavailable => l10n.failureEmailUnavailable,
    AppFailureType.invalidData => l10n.failureInvalidData,
    AppFailureType.subscriptionInactive => l10n.failureSubscriptionInactive,
    AppFailureType.multipleCompanies => l10n.failureMultipleCompanies,
    AppFailureType.signInAgain => l10n.failureSignInAgain,
    AppFailureType.alreadyOnPlan => l10n.failureAlreadyOnPlan,
    AppFailureType.planUnavailable => l10n.failurePlanUnavailable,
    AppFailureType.paymentUnavailable => l10n.failurePaymentUnavailable,
    AppFailureType.paymentUnconfirmed => l10n.failurePaymentUnconfirmed,
    AppFailureType.invitationInvalid => l10n.failureInvitationInvalid,
    AppFailureType.alreadyMember => l10n.failureAlreadyMember,
    AppFailureType.emailNotSent => l10n.failureEmailNotSent,
    AppFailureType.privacyPolicyChanged => l10n.failurePrivacyPolicyChanged,
    AppFailureType.currentPasswordInvalid => l10n.failureCurrentPassword,
    AppFailureType.passwordChangeRequired => l10n.failurePasswordChange,
    AppFailureType.temporaryPasswordExpired => l10n.failureTemporaryExpired,
    AppFailureType.hoursOverlap => l10n.failureHoursOverlap,
    AppFailureType.hoursChanged => l10n.failureHoursChanged,
    AppFailureType.hoursNotEditable => l10n.failureHoursNotEditable,
    AppFailureType.hoursPeriodClosed => l10n.failureHoursPeriodClosed,
    AppFailureType.monthPending => l10n.failureMonthPending,
    AppFailureType.monthNotEnded => l10n.closingNotEnded,
    AppFailureType.monthNotClosed => l10n.failureMonthNotClosed,
    AppFailureType.leaveBalance => l10n.leaveIssueBalanceBlocked,
    AppFailureType.leaveOverlap => l10n.leaveIssueOverlap,
    AppFailureType.leaveNotActionable => l10n.failureLeaveNotActionable,
    AppFailureType.leaveOwnRequest => l10n.failureLeaveOwnRequest,
    AppFailureType.leaveTooOld => l10n.leaveIssueTooOld,
    AppFailureType.leaveNoCountedDay => l10n.leaveIssueNoDay,
    AppFailureType.leaveOwnBalance => l10n.failureLeaveOwnBalance,
    AppFailureType.leaveTypeNameTaken => l10n.failureLeaveTypeNameTaken,
    AppFailureType.holidayExists => l10n.failureHolidayExists,
    AppFailureType.hoursInFuture => l10n.failureHoursInFuture,
    AppFailureType.hoursTooOld => l10n.failureHoursTooOld,
    AppFailureType.hoursSelfReview => l10n.failureHoursSelfReview,
    AppFailureType.managerCycle => l10n.failureManagerCycle,
    AppFailureType.managerNoAccount => l10n.failureManagerNoAccount,
    AppFailureType.employeeNotFound => l10n.failureEmployeeNotFound,
    AppFailureType.employeeArchived => l10n.failureEmployeeArchived,
    AppFailureType.unknown => l10n.stateErrorGeneric,
  };
}

/// Message affichable pour n'importe quelle erreur (jamais de trace technique).
String errorMessage(Object error, AppLocalizations l10n) =>
    error is AppFailure ? error.message(l10n) : l10n.stateErrorGeneric;

/// Échec explicite des dépôts non encore reliés à l'API : jamais de faux succès.
Future<T> notConfigured<T>() =>
    Future<T>.error(const AppFailure(AppFailureType.notConfigured));
