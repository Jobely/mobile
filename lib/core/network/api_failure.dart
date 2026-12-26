import 'package:jobely/core/errors/app_failure.dart';

/// Codes d'erreur stables de l'API → échecs affichables.
const Map<String, AppFailureType> _types = <String, AppFailureType>{
  'invalid_credentials': AppFailureType.invalidCredentials,
  'rate_limited': AppFailureType.rateLimited,
  'code_invalid': AppFailureType.invalidCode,
  'code_expired': AppFailureType.codeExpired,
  'email_not_verified': AppFailureType.emailNotVerified,
  'email_already_verified': AppFailureType.emailAlreadyVerified,
  'email_send_failed': AppFailureType.codeNotSent,
  'email_unavailable': AppFailureType.emailUnavailable,
  'validation_error': AppFailureType.invalidData,
  'permission_denied': AppFailureType.forbidden,
  'module_not_included': AppFailureType.planUnavailable,
  'subscription_restricted': AppFailureType.subscriptionInactive,
  'employee_limit_reached': AppFailureType.planLimitReached,
  'already_member': AppFailureType.alreadyMember,
  'invitation_invalid': AppFailureType.invitationInvalid,
  'email_delivery_failed': AppFailureType.emailNotSent,
  'email_not_configured': AppFailureType.emailNotSent,
  'invitation_not_configured': AppFailureType.notConfigured,
  'privacy_policy_changed': AppFailureType.privacyPolicyChanged,
  'current_password_invalid': AppFailureType.currentPasswordInvalid,
  'password_change_required': AppFailureType.passwordChangeRequired,
  'temporary_password_expired': AppFailureType.temporaryPasswordExpired,
  'contact_not_configured': AppFailureType.notConfigured,
  'payment_not_configured': AppFailureType.notConfigured,
  'payment_provider_unavailable': AppFailureType.paymentUnavailable,
  'payment_in_progress': AppFailureType.paymentUnavailable,
  'already_on_plan': AppFailureType.alreadyOnPlan,
  'already_renewed': AppFailureType.alreadyOnPlan,
  'plan_unavailable': AppFailureType.planUnavailable,
  'price_unavailable': AppFailureType.planUnavailable,
  'region_unavailable': AppFailureType.planUnavailable,
  'invoice_not_payable': AppFailureType.planUnavailable,
  'time_entry_overlap': AppFailureType.hoursOverlap,
  'time_entry_changed': AppFailureType.hoursChanged,
  'time_entry_not_editable': AppFailureType.hoursNotEditable,
  'self_review_forbidden': AppFailureType.hoursSelfReview,
  'leader_without_account': AppFailureType.leaderNoAccount,
  'group_name_taken': AppFailureType.groupNameTaken,
  'responsibility_name_taken': AppFailureType.roleNameTaken,
  'responsibility_disabled': AppFailureType.roleDisabled,
  'right_needs_whole_company': AppFailureType.roleWholeCompany,
  'employee_not_found': AppFailureType.employeeNotFound,
  'employee_archived': AppFailureType.employeeArchived,
  'cannot_archive_self': AppFailureType.departureSelf,
  'owner_protected': AppFailureType.departureOwner,
  'last_owner': AppFailureType.departureOwner,
  'work_category_name_taken': AppFailureType.workCategoryNameTaken,
  'last_work_category': AppFailureType.lastWorkCategory,
  'period_closed': AppFailureType.hoursPeriodClosed,
  'period_has_pending': AppFailureType.monthPending,
  'period_not_ended': AppFailureType.monthNotEnded,
  'period_not_closed': AppFailureType.monthNotClosed,
  'leave_balance_insufficient': AppFailureType.leaveBalance,
  'leave_overlap': AppFailureType.leaveOverlap,
  'leave_not_actionable': AppFailureType.leaveNotActionable,
  'own_leave_forbidden': AppFailureType.leaveOwnRequest,
  'own_balance_forbidden': AppFailureType.leaveOwnBalance,
  'leave_type_name_taken': AppFailureType.leaveTypeNameTaken,
  'holiday_exists': AppFailureType.holidayExists,
  'year_not_ended': AppFailureType.yearNotEnded,
  'password_confirmation_required': AppFailureType.stepUpRequired,
  'own_compensation_forbidden': AppFailureType.ownCompensation,
  'compensation_ended': AppFailureType.compensationEnded,
  'contribution_ended': AppFailureType.contributionEnded,
  'contribution_name_taken': AppFailureType.contributionNameTaken,
  'payroll_not_configured': AppFailureType.notConfigured,
  'payroll_key_mismatch': AppFailureType.notConfigured,
  'member_without_account': AppFailureType.leaderNoAccount,
  'pay_validated': AppFailureType.payValidated,
  'pay_changed': AppFailureType.payChanged,
  'pay_incomplete': AppFailureType.payIncomplete,
  'pay_not_prepared': AppFailureType.payNotPrepared,
  'second_person_required': AppFailureType.paySecondPerson,
  'too_many_lines': AppFailureType.payTooManyLines,
  'pay_not_validated': AppFailureType.payNotValidated,
  'payment_changed': AppFailureType.paymentChanged,
  'payout_cancelled': AppFailureType.payoutCancelled,
  'nothing_to_export': AppFailureType.nothingToExport,
  'owner_has_all_rights': AppFailureType.ownerHasAllRights,
  'mfa_code_required': AppFailureType.mfaCodeRequired,
  'mfa_setup_required': AppFailureType.mfaSetupRequired,
  'mfa_already_enabled': AppFailureType.mfaAlreadyEnabled,
  'mfa_not_enabled': AppFailureType.mfaNotEnabled,
  'mfa_enable_first': AppFailureType.mfaEnableFirst,
  'mfa_reset_by_support': AppFailureType.mfaResetBySupport,
  'mfa_not_configured': AppFailureType.notConfigured,
  'current_device': AppFailureType.currentDevice,
};

/// Règles de saisie que seul le serveur peut vérifier (heure de l'entreprise).
const Map<String, AppFailureType> _rules = <String, AppFailureType>{
  'isDifferent': AppFailureType.passwordUnchanged,
  'notInFuture': AppFailureType.hoursInFuture,
  'tooOld': AppFailureType.hoursTooOld,
  'categoryNotOffered': AppFailureType.workCategoryNotOffered,
  'leaveTooOld': AppFailureType.leaveTooOld,
  'noCountedDay': AppFailureType.leaveNoCountedDay,
  'notBeforeStart': AppFailureType.beforeStart,
  'notFuture': AppFailureType.payoutDate,
  'notBeforeMonth': AppFailureType.payoutDate,
};

AppFailure apiFailure(int status, Object? code, [Object? fields]) {
  if (code == 'validation_error' && fields is List<dynamic>) {
    for (final Object? f in fields) {
      final Object? rules = f is Map<String, dynamic> ? f['rules'] : null;
      final AppFailureType? type = rules is List<dynamic> && rules.isNotEmpty
          ? _rules[rules.first]
          : null;
      if (type != null) return AppFailure(type);
    }
  }
  final AppFailureType? known = _types[code];
  if (known != null) return AppFailure(known);
  return AppFailure(switch (status) {
    401 => AppFailureType.sessionExpired,
    402 => AppFailureType.subscriptionInactive,
    403 => AppFailureType.forbidden,
    429 => AppFailureType.rateLimited,
    _ => AppFailureType.unknown,
  });
}
