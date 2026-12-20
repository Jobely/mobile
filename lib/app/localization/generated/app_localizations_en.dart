// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Jobely';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get stateEmptyTitle => 'Nothing to show yet';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateErrorGeneric =>
      'The operation could not be completed. Please try again.';

  @override
  String get pendingFeatureTitle => 'Coming soon';

  @override
  String get pendingFeatureMessage =>
      'This screen will be available in an upcoming version.';

  @override
  String get failureNetwork =>
      'Unable to connect. Check your network and try again.';

  @override
  String get failureInvalidCredentials =>
      'Incorrect email address or password.';

  @override
  String get failureInvalidCode => 'Invalid or expired code.';

  @override
  String get failureRateLimited =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get failureNotConfigured => 'This service is not available yet.';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPhoneInvalid => 'Enter a valid phone number.';

  @override
  String validationPasswordTooShort(int min) {
    return 'The password must be at least $min characters long.';
  }

  @override
  String get validationPasswordWeak =>
      'Use at least one uppercase letter and one number.';

  @override
  String get validationPasswordMismatch => 'The passwords do not match.';

  @override
  String get validationCodeInvalid => 'Enter all 6 digits of the code.';

  @override
  String get validationAmountInvalid => 'Enter a valid amount.';

  @override
  String get welcomeTitle => 'Manage your team, simply.';

  @override
  String get welcomeSubtitle =>
      'Hours, leave and payroll in one place, with full confidentiality.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get welcomeCardHoursLabel => 'Confirmed hours';

  @override
  String get welcomeCardHoursValue => '32 h this week';

  @override
  String get welcomeCardLeaveLabel => 'Leave approved';

  @override
  String get welcomeCardLeaveValue => 'Jan 4 – 8';

  @override
  String get welcomeCardPayrollLabel => 'Payroll ready';

  @override
  String get welcomeCardPayrollValue => 'December 2026';

  @override
  String get authLoginTitle => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Sign in to your company workspace.';

  @override
  String get authEmailLabel => 'Work email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authForgotPasswordLink => 'Forgot your password?';

  @override
  String get authLoginButton => 'Sign in';

  @override
  String get authTwoFactorNotice =>
      'Two-step verification may be required for sensitive access.';

  @override
  String get authNewCompanyPrompt => 'New company?';

  @override
  String get authCreateCompanyLink => 'Create my workspace';

  @override
  String get authForgotTitle => 'Forgot your password';

  @override
  String get authForgotSubtitle =>
      'Enter your work email. We will send you a code to reset your password.';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authVerifyTitle => 'Check your email';

  @override
  String authVerifySubtitle(String email) {
    return 'A 6-digit code was sent to $email.';
  }

  @override
  String authOtpDigitLabel(int position) {
    return 'Digit $position';
  }

  @override
  String authResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authVerifyButton => 'Verify';

  @override
  String get authResetTitle => 'New password';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String authRuleMinLength(int min) {
    return '$min characters minimum';
  }

  @override
  String get authRuleUpperAndDigit => 'One uppercase letter and one number';

  @override
  String get authResetButton => 'Update';

  @override
  String get authUpdatedTitle => 'Password updated';

  @override
  String get authUpdatedMessage =>
      'Your other sessions have been signed out for your security.';
}
