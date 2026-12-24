import 'package:jobely/core/errors/app_failure.dart';

/// Codes d'erreur stables de l'API → échecs affichables.
const Map<String, AppFailureType> _types = <String, AppFailureType>{
  'invalid_credentials': AppFailureType.invalidCredentials,
  'rate_limited': AppFailureType.rateLimited,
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
};

AppFailure apiFailure(int status, String? code) {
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
