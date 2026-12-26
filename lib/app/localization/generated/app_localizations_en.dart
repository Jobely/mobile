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
  String get failureInvalidCode =>
      'Incorrect code. Check the digits you entered.';

  @override
  String get failureCodeExpired =>
      'This code is no longer valid. Request a new one.';

  @override
  String get failurePasswordUnchanged =>
      'Choose a password different from the current one.';

  @override
  String get failureEmailNotVerified =>
      'Confirm your email address first, or share a link.';

  @override
  String get failureEmailAlreadyVerified =>
      'Your email address is already confirmed.';

  @override
  String get failureCodeNotSent =>
      'The email could not be sent. Please try again in a moment.';

  @override
  String get emailVerifyTitle => 'Confirm your email address';

  @override
  String emailVerifySent(String email) {
    return 'A 6-digit code has been sent to $email. It is valid for 15 minutes. Remember to check your spam folder.';
  }

  @override
  String emailVerifyIntro(String email) {
    return 'A code will be sent to $email.';
  }

  @override
  String get emailVerifyWrong => 'Wrong address?';

  @override
  String get emailVerifiedDone => 'Email address confirmed.';

  @override
  String get emailChangeTitle => 'Correct the address';

  @override
  String get emailChangeMessage =>
      'A code will be sent to the new address. It replaces the old one once the code is entered.';

  @override
  String get emailChangePageTitle => 'Change email address';

  @override
  String emailChangePageMessage(String email) {
    return 'Your current address is $email. A code will be sent to the new one, which replaces it once the code is entered. You will then sign in with the new address.';
  }

  @override
  String get emailNewLabel => 'New email address';

  @override
  String emailUnverifiedNotice(String email) {
    return 'Confirm your address $email: it lets you recover your account if you forget your password.';
  }

  @override
  String emailUnverifiedInvite(String email) {
    return 'Confirm your address $email to be able to send invitations by email.';
  }

  @override
  String get emailUnverifiedAction => 'Confirm my address';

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
    return 'If an account exists for $email, a 6-digit code has just been sent to it. It is valid for 15 minutes. Remember to check your spam folder.';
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
      'For your security, all your devices have been signed out.';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonLater => 'Later';

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get failurePlanLimitReached =>
      'Your plan\'s collaborator limit has been reached.';

  @override
  String get failurePaymentDeclined => 'The payment was declined.';

  @override
  String get validationCardNumberInvalid => 'Invalid card number.';

  @override
  String get validationCardExpiryInvalid => 'Invalid or expired date.';

  @override
  String get validationSecurityCodeInvalid => 'Invalid security code.';

  @override
  String get companyCreateTitle => 'Let\'s set up your company workspace';

  @override
  String get companyCreateSubtitle =>
      'The country is used to prepare leave and payroll rules, and sets the currency.';

  @override
  String get companyNameLabel => 'Company name';

  @override
  String get companyCountryLabel => 'Country';

  @override
  String get companyCountryHint => 'Choose a country';

  @override
  String companyCurrencyNote(String currency) {
    return 'Currency: $currency. It will be used for pay and can\'t be changed later.';
  }

  @override
  String get companyTimeZoneLabel => 'Time zone';

  @override
  String get companyHeadcountLabel => 'Number of collaborators';

  @override
  String companyHeadcountRange(int min, int max) {
    return '$min to $max';
  }

  @override
  String companyHeadcountOpen(int min) {
    return '$min or more';
  }

  @override
  String get plansTitle => 'Choose your plan';

  @override
  String plansSubtitleMonthly(int days) {
    return '$days-day free trial, no commitment.';
  }

  @override
  String plansSubtitleAnnual(int percent) {
    return 'Annual billing: $percent% savings.';
  }

  @override
  String get plansCycleMonthly => 'Monthly';

  @override
  String get plansCycleAnnual => 'Annual';

  @override
  String get plansPerMonth => '/ month';

  @override
  String get plansPerYear => '/ year';

  @override
  String get plansRecommended => 'Recommended';

  @override
  String plansCollaboratorLimit(int limit) {
    return 'Up to $limit collaborators';
  }

  @override
  String get plansEnterprisePrompt => 'Large enterprise?';

  @override
  String get plansLaterTitle => 'Choose your plan later?';

  @override
  String plansLaterMessage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Your company space is created and your free trial is open ($_temp0). You can choose a plan at any time in the settings.';
  }

  @override
  String get plansLaterConfirm => 'Continue with the trial';

  @override
  String get plansLaterStay => 'Stay here';

  @override
  String get plansContactTeam => 'contact the team';

  @override
  String plansTrialLink(int days) {
    return 'Try free for $days days · pay later';
  }

  @override
  String trialActivatedTitle(int days) {
    return '$days-day trial activated';
  }

  @override
  String trialActivatedMessage(String date) {
    return 'Enjoy Jobely until $date. No payment is requested now. We will notify you before the trial ends.';
  }

  @override
  String get trialChoosePlan => 'Choose a paid plan';

  @override
  String get paymentMethodTitle => 'Payment method';

  @override
  String paymentSummaryPlan(String plan, String cycle) {
    return '$plan · $cycle';
  }

  @override
  String paymentRenewsOn(String date) {
    return 'Renews on $date';
  }

  @override
  String get paymentMethodCard => 'Bank card';

  @override
  String get paymentMethodCardHint => 'Visa, Mastercard';

  @override
  String get paymentMethodPaypal => 'PayPal';

  @override
  String get paymentMethodPaypalHint => 'PayPal account';

  @override
  String get paymentMethodSepa => 'SEPA direct debit';

  @override
  String get paymentMethodSepaHint => 'Bank mandate';

  @override
  String get paymentMethodMobileMoney => 'Mobile Money';

  @override
  String get paymentMethodMobileMoneyHint => 'Pay from your phone';

  @override
  String get paymentCardTitle => 'Card payment';

  @override
  String get cardNumberLabel => 'Card number';

  @override
  String get cardNumberHint => '1234 1234 1234 1234';

  @override
  String get cardHolderLabel => 'Name on card';

  @override
  String get cardHolderHint => 'First Last';

  @override
  String get cardExpiryLabel => 'Expiry';

  @override
  String get cardExpiryHint => 'MM/YY';

  @override
  String get cardSecurityLabel => 'Security code';

  @override
  String get cardSecurityHint => 'CVC';

  @override
  String get cardSecureNotice =>
      'Your card details are processed by a secure payment provider.';

  @override
  String paymentPayButton(String amount) {
    return 'Pay $amount';
  }

  @override
  String get paymentProcessingTitle => 'Payment in progress…';

  @override
  String get paymentProcessingMessage =>
      'Do not close the app. Confirmation from your bank may be requested.';

  @override
  String get subscriptionActivatedTitle => 'Subscription activated';

  @override
  String get subscriptionActivatedMessage => 'Your payment has been confirmed.';

  @override
  String get summaryPlan => 'Plan';

  @override
  String get summaryAmount => 'Amount';

  @override
  String get summaryNextRenewal => 'Next renewal';

  @override
  String get subscriptionInviteTeam => 'Invite my collaborators';

  @override
  String get paymentFailedTitle => 'The payment failed';

  @override
  String get paymentFailedMessage =>
      'Your payment method was declined. Check the details or try another method.';

  @override
  String get paymentChooseOther => 'Choose another method';

  @override
  String get inviteTitle => 'Invite your team';

  @override
  String get inviteCapacityLabel => 'Collaborators included in the plan';

  @override
  String inviteCapacityValue(int used, int limit) {
    return '$used / $limit';
  }

  @override
  String get inviteEmailLabel => 'Email address';

  @override
  String get inviteRoleLabel => 'Initial role';

  @override
  String get inviteSend => 'Send invitation';

  @override
  String get inviteSkip => 'Skip this step · invite later';

  @override
  String get inviteStatusAccepted => 'Accepted';

  @override
  String get inviteStatusPending => 'Invitation sent';

  @override
  String get inviteStatusExpired => 'Expired';

  @override
  String get navHome => 'Home';

  @override
  String get navHours => 'Hours';

  @override
  String get navLeave => 'Leave';

  @override
  String get navPay => 'Pay';

  @override
  String get navProfile => 'Profile';

  @override
  String get navTeam => 'Team';

  @override
  String get navRoles => 'Roles';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonSeeAll => 'See all';

  @override
  String daysCount(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '$countString day',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get timeNow => 'Just now';

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeHoursAgo(int hours) {
    return '$hours h';
  }

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min';
  }

  @override
  String get failureForbidden => 'You are not allowed to perform this action.';

  @override
  String get failureStepUpRequired => 'Confirm your password to continue.';

  @override
  String get failureNetworkTitle => 'Unable to connect';

  @override
  String get failureNetworkMessage =>
      'Check your connection and try again. No action was recorded.';

  @override
  String get forbiddenTitle => 'Access not allowed';

  @override
  String get forbiddenMessage =>
      'Your role does not allow you to view this screen. Contact an administrator if you think this is a mistake.';

  @override
  String forbiddenPermission(String permission) {
    return 'Required permission: $permission';
  }

  @override
  String get forbiddenBackHome => 'Back to home';

  @override
  String get activateTitle => 'Activate your account';

  @override
  String activateSubtitle(String company) {
    return 'You have been invited to join $company. Choose your password.';
  }

  @override
  String get activateChoosePassword => 'Choose a password';

  @override
  String get activateButton => 'Activate my account';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String privacyUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get privacyUnderstood => 'Got it';

  @override
  String get contactTitle => 'Contact the Jobely team';

  @override
  String get contactSubtitle =>
      'Your mail app opens with the message ready to send.';

  @override
  String get contactMessageLabel => 'Message';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name 👋';
  }

  @override
  String get homeTodoTitle => 'To do';

  @override
  String get homeToday => 'Today';

  @override
  String get homeThisWeek => 'This week';

  @override
  String homeWeekOf(String total) {
    return 'of $total';
  }

  @override
  String get homeLeaveBalance => 'Leave balance';

  @override
  String get homeLeaveRequestAction => 'Request';

  @override
  String get homeDeclareHours => 'Declare my hours';

  @override
  String get calendarToday => 'Back to today';

  @override
  String get calendarShowWeek => 'Show one week only';

  @override
  String get calendarShowMonth => 'Show the whole month';

  @override
  String get calendarAddHours => 'Declare hours for this day';

  @override
  String get calendarWork => 'Working time';

  @override
  String get calendarHoliday => 'Public holiday';

  @override
  String get calendarAllDay => 'All day';

  @override
  String get calendarNothing => 'Nothing recorded for this day.';

  @override
  String get calendarHoursFailed => 'Your hours could not be loaded.';

  @override
  String get calendarAbsencesFailed =>
      'Your absences and the public holidays could not be loaded: the calendar is incomplete.';

  @override
  String get calendarChartTitle => 'Hours worked per week';

  @override
  String calendarChartTotal(String month, String total) {
    return '$month · $total in total';
  }

  @override
  String get calendarChartNote =>
      'All the hours you declared, confirmed or not.';

  @override
  String get calendarLegendTitle => 'Calendar colours and signs';

  @override
  String get calendarLegendDays => 'Days';

  @override
  String get calendarLegendHours => 'Hours';

  @override
  String get calendarLegendAbsences => 'Absences';

  @override
  String get calendarMarkFilled => 'Hours filled in, to be confirmed';

  @override
  String get calendarMarkConfirmed => 'Hours confirmed';

  @override
  String get calendarMarkCorrection => 'Correction requested';

  @override
  String get calendarMarkDisputed => 'Hours disputed';

  @override
  String get calendarLegendSelected => 'Selected day';

  @override
  String get calendarLegendOther => 'Other absence';

  @override
  String get calendarLegendPending => 'Dashed circle: request pending';

  @override
  String get assistantTitle => 'Jobe';

  @override
  String get assistantNotice =>
      'Jobe\'s answers are suggestions to check. It reads and advises, but never approves or changes anything.';

  @override
  String get assistantEmpty =>
      'Ask about hours, absences or what needs your attention.';

  @override
  String get assistantHint => 'Your question';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantThinking => 'Jobe is preparing an answer…';

  @override
  String get assistantPrivacy =>
      'Leave out private details such as health, pay or addresses.';

  @override
  String assistantRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages left today',
      one: '1 message left today',
      zero: 'You have used all your messages for today. Jobe is back tomorrow.',
    );
    return '$_temp0';
  }

  @override
  String get assistantIdeaPriorities => 'What should I do first?';

  @override
  String get assistantIdeaMissingHours =>
      'Who has days without hours this month?';

  @override
  String get assistantIdeaAbsences => 'Who will be away soon?';

  @override
  String assistantHoursToAnswer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of your entries to review',
      one: '1 of your entries to review',
    );
    return '$_temp0';
  }

  @override
  String assistantMonthToClose(String month) {
    return '$month: month to close';
  }

  @override
  String get assistantUnavailable => 'Jobe is not available yet.';

  @override
  String get assistantAskOwner =>
      'Jobe is not turned on in your company. Only the owner can turn it on.';

  @override
  String get assistantEnableTitle => 'Turn on Jobe for your company?';

  @override
  String get assistantEnableMessage =>
      'Jobe helps managers keep track of their team. To answer, it sends figures to an AI service (Cloudflare): hours, activities and absence dates. Names are replaced with codes. Pay and absence reasons are never sent.\n\nEveryone only gets what their rights allow, and only they can see their conversation. You can turn Jobe off at any time.';

  @override
  String get assistantEnable => 'Turn on Jobe';

  @override
  String get assistantDisable => 'Turn off Jobe';

  @override
  String get assistantDisableTitle => 'Turn off Jobe?';

  @override
  String get assistantDisableMessage =>
      'Nobody in the company will be able to ask it questions. Conversations are deleted automatically after 30 days.';

  @override
  String get assistantClear => 'Clear conversation';

  @override
  String get assistantClearTitle => 'Clear the conversation?';

  @override
  String get assistantClearMessage =>
      'Your questions and Jobe\'s answers will be deleted. Messages already used today still count.';

  @override
  String get failureAssistantLimit =>
      'You have used all your messages for today. Jobe is back tomorrow.';

  @override
  String get failureAssistantExhausted =>
      'Jobe has reached its limit for today and is back tomorrow. This message does not count.';

  @override
  String get failureAssistantUnavailable =>
      'Jobe is not responding right now. This message does not count.';

  @override
  String get auditActAssistantEnabled => 'Jobe turned on';

  @override
  String get auditActAssistantDisabled => 'Jobe turned off';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notifFilterAll => 'All';

  @override
  String notifFilterUnread(int count) {
    return 'Unread · $count';
  }

  @override
  String get notifEmptyTitle => 'No notifications';

  @override
  String get notifEmptyMessage =>
      'You\'re all caught up. New items will appear here.';

  @override
  String get notifFootnote => 'No salary amounts appear in notifications.';

  @override
  String get notifCategoryHours => 'Hours';

  @override
  String get notifCategoryLeave => 'Leave';

  @override
  String get notifCategoryPayroll => 'Pay';

  @override
  String get notifCategoryTeam => 'Team';

  @override
  String get tsStatusSubmitted => 'Submitted';

  @override
  String get tsStatusConfirmed => 'Confirmed';

  @override
  String get tsStatusDisputed => 'Disputed';

  @override
  String get tsStatusCorrectionRequested => 'Correction requested';

  @override
  String get tsStatusCorrected => 'Corrected';

  @override
  String get tsStatusClosed => 'Closed';

  @override
  String get hoursTitle => 'My hours';

  @override
  String get hoursPreviousWeek => 'Previous week';

  @override
  String get hoursNextWeek => 'Next week';

  @override
  String hoursTotalDeclared(String total) {
    return 'Total declared: $total';
  }

  @override
  String get hoursEmptyTitle => 'No hours this week';

  @override
  String get hoursEmptyMessage =>
      'Declare your hours so your team leader can review them.';

  @override
  String get hoursErrorBreakTooLong =>
      'The break must be shorter than the declared time range.';

  @override
  String get declareTitle => 'Declare hours';

  @override
  String get declareDate => 'Date';

  @override
  String get declareStart => 'Start';

  @override
  String get declareEnd => 'End';

  @override
  String get declareBreak => 'Break';

  @override
  String get declareComment => 'Description note (optional)';

  @override
  String get declareEstimatedDuration => 'Estimated duration';

  @override
  String get declareServerNote =>
      'The official duration is confirmed by the server on submission.';

  @override
  String get declareSubmit => 'Submit the declaration';

  @override
  String get declareFixErrors =>
      'Some information needs fixing. Nothing was sent.';

  @override
  String get summaryAmountDuration => 'Duration';

  @override
  String get disputeManagerDefault => 'your team leader';

  @override
  String get leaveTitle => 'My leave';

  @override
  String get leaveMyRequests => 'My absences';

  @override
  String get leaveNoRequests => 'No absence yet.';

  @override
  String get leaveTeamAbsences => 'Team absences';

  @override
  String get leaveStatusPending => 'Pending';

  @override
  String get leaveStatusApproved => 'Approved';

  @override
  String get leaveStatusRejected => 'Refused';

  @override
  String get leaveStatusCancelled => 'Cancelled';

  @override
  String get leaveRequestTitle => 'New absence';

  @override
  String get leaveType => 'Absence type';

  @override
  String get leaveFrom => 'From';

  @override
  String get leaveTo => 'To';

  @override
  String get leavePreviewDays => 'Days counted';

  @override
  String get leavePreviewBalanceAfter => 'Balance after request';

  @override
  String get leaveRequestSubmit => 'Send request';

  @override
  String get teamLeaveTitle => 'Team leave';

  @override
  String teamLeavePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests',
      one: '1 pending request',
      zero: 'No pending requests',
    );
    return '$_temp0';
  }

  @override
  String get leaveApprove => 'Approve';

  @override
  String get leaveRefuse => 'Refuse';

  @override
  String get leaveRefuseTitle => 'Refuse the request';

  @override
  String get leaveRefuseReason => 'Reason for refusal (required)';

  @override
  String get payTitle => 'My pay';

  @override
  String get payEstimateCaption =>
      'Indicative estimate: it may change until payroll is approved.';

  @override
  String get payHistory => 'History';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSecurity => 'Security';

  @override
  String get profileTwoFactor => 'Two-step verification';

  @override
  String get profileBiometric => 'Biometric unlock';

  @override
  String get profileDevices => 'Connected devices';

  @override
  String get profileEmail => 'Email address';

  @override
  String get profileEmailToConfirm => 'To confirm';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileMyData => 'My data';

  @override
  String get profileExportData => 'Export my data';

  @override
  String get profileExportRequested => 'Export request recorded.';

  @override
  String get profileRectification => 'Request a correction';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'Your session will be closed on this device.';

  @override
  String get teamTitle => 'My team';

  @override
  String teamPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declarations to review',
      one: '1 declaration to review',
      zero: 'No declarations to review',
    );
    return '$_temp0';
  }

  @override
  String get teamHoursToReview => 'Declarations to review';

  @override
  String get teamLeavesToDecide => 'Leave to review';

  @override
  String get teamAbsentToday => 'Away today';

  @override
  String teamMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String teamMemberAbsent(String name) {
    return '$name, away today';
  }

  @override
  String get teamInvite => 'Invite';

  @override
  String get teamToReview => 'To review';

  @override
  String get teamAwaiting => 'Waiting';

  @override
  String teamDeclarationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declarations',
      one: '1 declaration',
    );
    return '$_temp0';
  }

  @override
  String teamShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more people',
      one: 'Show 1 more person',
    );
    return '$_temp0';
  }

  @override
  String teamBreak(String duration) {
    return 'Break $duration';
  }

  @override
  String get teamManageTitle => 'Manage';

  @override
  String get teamEmptyTitle => 'All caught up';

  @override
  String get teamEmptyMessage => 'No declarations to review right now.';

  @override
  String get teamConfirm => 'Confirm';

  @override
  String get employeeTeam => 'Team';

  @override
  String get employeeContract => 'Contract';

  @override
  String get employeeArrival => 'Start date';

  @override
  String get employeeMonthHours => 'Hours this month';

  @override
  String get employeeDisputed => 'Disputed declarations';

  @override
  String get employeeCompensation => 'Compensation';

  @override
  String get employeeRestricted => 'Restricted access';

  @override
  String get employeePrivacyNote =>
      'Personal data is shown according to your permissions.';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleLeave => 'Leave';

  @override
  String get rolesTitle => 'Responsibilities';

  @override
  String get rolesNote =>
      'The owner has every right. Every change is immediate and logged.';

  @override
  String get subAdminTitle => 'Subscription and billing';

  @override
  String get subAdminBilling => 'Billing';

  @override
  String get subAdminNextBilling => 'Next billing';

  @override
  String get subAdminStatus => 'Status';

  @override
  String get subAdminStatusActive => 'Active';

  @override
  String get subAdminStatusCancelled => 'Cancelled';

  @override
  String get subAdminChangePlan => 'Change plan';

  @override
  String get subAdminCancel => 'Cancel subscription';

  @override
  String get subAdminCancelTitle => 'Cancel the subscription?';

  @override
  String get subAdminCancelMessage =>
      'Your access stays open until the end of the period already paid, with no refund. Your data is kept and you can resubscribe.';

  @override
  String get subAdminInvoices => 'Invoices';

  @override
  String get subAdminInvoicePaid => 'Paid';

  @override
  String get subAdminInvoiceUnpaid => 'To pay';

  @override
  String get subAdminDataKept => 'Company data is never deleted automatically.';

  @override
  String get auditTitle => 'Audit log';

  @override
  String get auditSubtitle => 'Sensitive company operations';

  @override
  String get auditEmptyTitle => 'No entries';

  @override
  String get auditEmptyMessage => 'Sensitive operations will appear here.';

  @override
  String get auditNote => 'The log contains no pay amounts.';

  @override
  String get auditCategoryPayroll => 'Payroll';

  @override
  String get auditCategoryRoles => 'Roles';

  @override
  String get auditCategoryHours => 'Hours';

  @override
  String get auditCategoryAccess => 'Access';

  @override
  String get auditCategorySubscription => 'Subscription';

  @override
  String get restrictedTitle => 'Payment required';

  @override
  String restrictedMessage(String date) {
    return 'Your access is kept until $date. Update your payment to restore all features.';
  }

  @override
  String get restrictedCapViewData => 'View your data';

  @override
  String get restrictedCapRegularize => 'Update payment';

  @override
  String get restrictedCapExport => 'Export your data';

  @override
  String get restrictedCapCreate => 'Create employees';

  @override
  String get restrictedUpdatePayment => 'Update payment';

  @override
  String get restrictedExport => 'Export my data';

  @override
  String get restrictedNote =>
      'Your data is never deleted because of a payment failure.';

  @override
  String get failureSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get failureEmailUnavailable =>
      'This email address cannot be used. If you already have an account, sign in.';

  @override
  String get failureInvalidData =>
      'Some information is not valid. Please check your entries.';

  @override
  String get failureSubscriptionInactive =>
      'Your company\'s access is suspended. Contact your administrator.';

  @override
  String get failureSignInAgain =>
      'Your account has been created. Sign in to continue.';

  @override
  String get failureAlreadyOnPlan =>
      'You are already on this plan and the current period is paid.';

  @override
  String get failurePlanUnavailable =>
      'This change is not possible at the moment.';

  @override
  String get failurePaymentUnavailable =>
      'The payment service is not responding. Try again in a moment.';

  @override
  String get failurePaymentUnconfirmed =>
      'Your payment is not confirmed yet. If it goes through, your subscription will be activated automatically.';

  @override
  String get failureInvitationInvalid =>
      'This invitation is no longer valid. Ask your administrator for a new one.';

  @override
  String get failureAlreadyMember =>
      'This person already has an account in the company.';

  @override
  String get failureEmailNotSent =>
      'The email could not be sent. Create a link to share instead.';

  @override
  String get companyAccountSection => 'Your owner account';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String activateSubtitleExisting(String company) {
    return 'You have been invited to join $company. Enter the password of your existing Jobely account.';
  }

  @override
  String get paymentHostedNotice =>
      'Payment takes place on our provider\'s secure page. Jobely never sees or stores your card or mobile money details.';

  @override
  String get paymentHostedWaiting =>
      'Complete the payment on the page that opened, then come back here. The subscription is activated as soon as the payment is confirmed.';

  @override
  String get paymentReopen => 'Reopen the payment page';

  @override
  String get paymentStopWaiting => 'Pay later';

  @override
  String get paymentNoProvider => 'Online payment is not open yet.';

  @override
  String paymentPeriodUntil(String date) {
    return 'Period paid until $date';
  }

  @override
  String paymentCreditLine(String amount) {
    return 'Remaining time deducted: $amount';
  }

  @override
  String paymentScheduledNotice(String date) {
    return 'This change will take effect on $date. There is nothing to pay today.';
  }

  @override
  String get paymentScheduleButton => 'Schedule the change';

  @override
  String get paymentKeepNotice =>
      'You keep your current plan; the scheduled change is cancelled.';

  @override
  String get paymentKeepButton => 'Keep my plan';

  @override
  String get planChangeSaved => 'Your choice has been saved.';

  @override
  String get subAdminStatusTrial => 'Free trial';

  @override
  String get subAdminStatusGrace => 'Payment overdue';

  @override
  String get subAdminStatusInactive => 'Inactive';

  @override
  String get subAdminTrialEnd => 'Trial ends';

  @override
  String get subAdminAccessUntil => 'Access until';

  @override
  String get subAdminNextPlan => 'Next plan';

  @override
  String subAdminNextPlanValue(String plan, String date) {
    return '$plan, on $date';
  }

  @override
  String get subAdminResume => 'Undo cancellation';

  @override
  String get restrictedEndedMessage =>
      'Your company\'s trial or subscription has ended. Choose a plan to restore all features.';

  @override
  String get inviteRoleNote =>
      'The invited person joins the company as an employee.';

  @override
  String get inviteShareLink => 'Create a link to share';

  @override
  String get inviteLinkTitle => 'Invitation link';

  @override
  String get inviteLinkMessage =>
      'This link is shown only once. Send it only to the invited person.';

  @override
  String get inviteLinkCopy => 'Copy link';

  @override
  String get inviteLinkCopied => 'Link copied';

  @override
  String get contactOpenMail => 'Open my mail app';

  @override
  String get contactTopicPlans => 'Plans';

  @override
  String get contactTopicSupport => 'Support';

  @override
  String get contactTopicBilling => 'Billing';

  @override
  String get contactDirect => 'Or write directly to:';

  @override
  String get contactCopyEmail => 'Copy address';

  @override
  String get contactEmailCopied => 'Address copied';

  @override
  String get contactNoMailApp =>
      'No mail app could be opened on this device. Copy the address above to write to us.';

  @override
  String get changePasswordImposed =>
      'You are signed in with a temporary password. Replace it with your own to open your workspace.';

  @override
  String get changePasswordOtherSessions =>
      'Your other devices will be signed out.';

  @override
  String get changePasswordCurrent => 'Current password';

  @override
  String get changePasswordButton => 'Save';

  @override
  String get changePasswordDone => 'Password saved';

  @override
  String get failureCurrentPassword => 'The current password is incorrect.';

  @override
  String get failurePasswordChange =>
      'Choose your own password in the app first.';

  @override
  String get failureTemporaryExpired =>
      'Your temporary password has expired. Use “Forgot password”, or open your invitation link again to get another one.';

  @override
  String renewalSoon(String plan, String date) {
    return 'Your $plan plan ends on $date. Renew now: the new period starts when this one ends, so you don\'t lose a single day.';
  }

  @override
  String renewalGrace(String plan, String date) {
    return 'The paid period of your $plan plan has ended. Renew before $date to avoid losing access. Your data is always kept.';
  }

  @override
  String get renewalButton => 'Renew';

  @override
  String renewalButtonAmount(String amount) {
    return 'Renew for $amount';
  }

  @override
  String get hoursErrorTooLong =>
      'A declaration covers 16 hours at most. Check the start and end times.';

  @override
  String get tsStatusCancelled => 'Cancelled';

  @override
  String get hoursEndsNextDay => 'The end is on the next day (night work).';

  @override
  String hoursRangeNextDay(String range) {
    return '$range (next day)';
  }

  @override
  String get hoursEntryTitle => 'Hours details';

  @override
  String get hoursRange => 'Time range';

  @override
  String get hoursProject => 'Project';

  @override
  String get hoursComment => 'Note';

  @override
  String get declareBreakNone => 'None';

  @override
  String get workCategoriesTitle => 'Activities';

  @override
  String get workCategoriesIntro =>
      'Your employees pick them from a list when declaring hours, instead of typing them.';

  @override
  String get workCategoriesHint => '1 to 3 activities.';

  @override
  String get declareCategoryRequired => 'Choose at least one activity.';

  @override
  String get declareActivity => 'Activity';

  @override
  String get declareActivityChoose => 'Choose an activity';

  @override
  String get declareActivityAnother => 'Add another activity';

  @override
  String get declareActivityRemove => 'Remove this activity';

  @override
  String get failureLastWorkCategory =>
      'Keep at least one activity on offer: one is needed to declare hours.';

  @override
  String get workCategoryAdd => 'Add an activity';

  @override
  String get workCategoryNameLabel => 'Name';

  @override
  String get workCategoryInactive => 'Inactive';

  @override
  String get workCategoryActive => 'Offer this activity';

  @override
  String get workCategoryActiveHint =>
      'When off, it stays in the history but is no longer offered.';

  @override
  String get workCategoryRenameHint =>
      'Hours already declared keep the old name.';

  @override
  String get failureWorkCategoryNotOffered =>
      'A selected activity is no longer offered. Check your selection, then send again.';

  @override
  String get failureWorkCategoryNameTaken =>
      'An activity already has this name.';

  @override
  String hoursOnBehalf(String name, String reason) {
    return 'Entered by $name. Reason: $reason';
  }

  @override
  String get hoursHistory => 'History';

  @override
  String hoursQuote(String text) {
    return '“$text”';
  }

  @override
  String get hoursEventSubmitted => 'Declared';

  @override
  String get hoursEventCorrected => 'Corrected';

  @override
  String get hoursEventCancelled => 'Cancelled (0 h)';

  @override
  String get hoursEventConfirmed => 'Confirmed';

  @override
  String get hoursEventDisputed => 'Disputed';

  @override
  String get hoursEventRequested => 'Correction requested';

  @override
  String get hoursEventCommented => 'Comment';

  @override
  String get hoursEventClosed => 'Closed';

  @override
  String get hoursEventReopened => 'Reopened';

  @override
  String get hoursCorrectAction => 'Correct';

  @override
  String get hoursCorrectTitle => 'Correct my hours';

  @override
  String get hoursCorrectSubmit => 'Save the correction';

  @override
  String get hoursCorrectReason => 'Reason for the correction (optional)';

  @override
  String get hoursCancelTitle => 'Cancel these hours';

  @override
  String get hoursCancelReason => 'Why cancel these hours?';

  @override
  String get hoursCancelAction => 'Set to 0 h';

  @override
  String get failureHoursOverlap =>
      'Hours are already declared for this time range. Correct the existing declaration instead.';

  @override
  String get failureHoursChanged =>
      'This declaration has just been changed. Review it before trying again.';

  @override
  String get failureHoursNotEditable =>
      'This declaration has changed: this action is no longer possible.';

  @override
  String get failureHoursPeriodClosed =>
      'This month is closed: its hours can no longer be changed.';

  @override
  String get failureHoursInFuture =>
      'You can only declare hours that are already over.';

  @override
  String get failureHoursTooOld =>
      'Hours can be declared up to 31 days back. Beyond that, contact HR or the owner.';

  @override
  String declareForOther(String name) {
    return 'For $name';
  }

  @override
  String get hoursReasonRequired =>
      'Reason (visible to the employee and their team leader)';

  @override
  String hoursSentBack(String name, String reason) {
    return '$name: “$reason”';
  }

  @override
  String get hoursMaintain => 'Keep my hours';

  @override
  String get hoursMaintainReason => 'Explain why these hours are right';

  @override
  String get hoursConfirmOwn => 'Confirm my hours';

  @override
  String get hoursReopen => 'Reopen these hours';

  @override
  String get hoursCorrectForOther => 'Correct on their behalf';

  @override
  String get hoursEventMaintained => 'Hours kept';

  @override
  String get sendBackTitle => 'Send back to the employee';

  @override
  String get sendBackAction => 'Send back';

  @override
  String get sendBackReason => 'Reason (the employee will read it)';

  @override
  String get sendBackCorrection => 'Request a correction';

  @override
  String get sendBackCorrectionHint => 'A mistake needs fixing.';

  @override
  String get sendBackDispute => 'Dispute';

  @override
  String get sendBackDisputeHint =>
      'You disagree: they correct or keep their hours.';

  @override
  String get teamWaiting => 'Waiting for an answer';

  @override
  String get teamNeedsOther =>
      'You entered these hours: someone else must confirm them.';

  @override
  String get membersTitle => 'Employees';

  @override
  String get membersSearch => 'Search';

  @override
  String get membersEmpty => 'No employee found';

  @override
  String get memberHoursTitle => 'Employee hours';

  @override
  String get memberHoursEmpty => 'No declaration for this week.';

  @override
  String get memberHoursAction => 'Their hours';

  @override
  String get homeHoursToAnswer => 'Hours to review';

  @override
  String get failureHoursSelfReview =>
      'You entered these hours: someone else must review them.';

  @override
  String get failureEmployeeNotFound =>
      'Employee not found, or outside your scope.';

  @override
  String get failureEmployeeArchived =>
      'This employee is archived. Restore them first.';

  @override
  String get closingTitle => 'Month closing';

  @override
  String get closingPreviousMonth => 'Previous month';

  @override
  String get closingNextMonth => 'Next month';

  @override
  String get closingOpen => 'Open';

  @override
  String get closingStatusClosed => 'Closed';

  @override
  String get closingEventReopened => 'Reopened';

  @override
  String get closingTotal => 'Confirmed hours';

  @override
  String get closingPending => 'Declarations to confirm';

  @override
  String get closingPendingTitle => 'To confirm before closing';

  @override
  String closingMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'And $count more declarations.',
      one: 'And one more declaration.',
    );
    return '$_temp0';
  }

  @override
  String get closingNoHours => 'No hours declared';

  @override
  String get closingNotEnded =>
      'This month is not over yet: it can be closed from next month.';

  @override
  String get closingAction => 'Close the month';

  @override
  String closingConfirmTitle(String month) {
    return '$month: close this month?';
  }

  @override
  String get closingConfirmMessage =>
      'No hours of this month can be added or changed afterwards. Only the owner can reopen the month.';

  @override
  String get closingConfirmAction => 'Close';

  @override
  String closingWithoutHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees have declared no hours.',
      one: 'One employee has declared no hours.',
    );
    return '$_temp0';
  }

  @override
  String get closingReopen => 'Reopen the month';

  @override
  String get closingReopenReason => 'Reason (kept in the history)';

  @override
  String get closingOwnerOnly => 'Only the owner can reopen this month.';

  @override
  String get failureMonthPending =>
      'Some hours must still be confirmed before closing this month.';

  @override
  String get failureMonthNotClosed => 'This month is no longer closed.';

  @override
  String get leaveNoBalance => 'No absence type has a balance in your company.';

  @override
  String leavePerMonth(String days) {
    return '$days per month';
  }

  @override
  String get leaveMovements => 'Balance history';

  @override
  String get leaveMoveCredit => 'Days earned';

  @override
  String get leaveMoveTaken => 'Leave taken';

  @override
  String get leaveMoveAdjustment => 'Adjustment';

  @override
  String get leaveMoveCarryOver => 'Carried over';

  @override
  String get leaveMoveExpiry => 'Days expired';

  @override
  String get leaveMoveReversal => 'Days returned';

  @override
  String get leaveAdjust => 'Adjust balance';

  @override
  String get leaveAdjustAdd => 'Add';

  @override
  String get leaveAdjustRemove => 'Remove';

  @override
  String get leaveAdjustDays => 'Number of days';

  @override
  String get leaveAdjustReason => 'Reason (visible to the employee)';

  @override
  String get leaveAdjustReasonHint => 'E.g. opening balance';

  @override
  String get leaveSettingsTitle => 'Leave settings';

  @override
  String get leaveSettingsIntro =>
      'This is a suggested starting point: adapt it to your rules and check it with your accountant.';

  @override
  String get leaveTypesTitle => 'Absence types';

  @override
  String get leaveTypeAdd => 'Add an absence type';

  @override
  String get leaveTypeInactive => 'Inactive';

  @override
  String get leaveRuleApproval => 'Needs approval';

  @override
  String get leaveRuleDeclaration => 'Declaration only';

  @override
  String get leaveRuleUnpaid => 'Unpaid';

  @override
  String get leaveWorkingDays => 'Days counted';

  @override
  String get leaveWorkingDaysHint =>
      'Only these days count as leave. Public holidays are never counted.';

  @override
  String get leaveTypeName => 'Name';

  @override
  String get leaveTypeApproval => 'Require approval';

  @override
  String get leaveTypeApprovalHint =>
      'Otherwise, the absence is recorded as soon as it is declared.';

  @override
  String get leaveTypePaid => 'Paid absence';

  @override
  String get leaveTypeConfidential => 'Hide the type from the team leader';

  @override
  String get leaveTypeConfidentialHint =>
      'The team leader sees “absent” and the dates. HR and the owner see everything.';

  @override
  String get leaveTypeBalance => 'Deduct from a balance of days';

  @override
  String get leaveTypeBlock => 'Refuse if the balance is too low';

  @override
  String get leaveTypeBlockHint =>
      'Otherwise, Jobely warns you and you decide.';

  @override
  String get leaveTypeActive => 'Offer this type';

  @override
  String get leaveTypeActiveHint =>
      'When off, it stays in the history but is no longer offered.';

  @override
  String get leaveTypePerMonth => 'Days earned per month';

  @override
  String get leaveTypePerMonthHint =>
      'Added to the balance at the end of each month. Leave empty to add nothing automatically.';

  @override
  String get leaveTypeBack => 'Declare a past absence';

  @override
  String get leaveTypeBackNone => 'No, from today onwards';

  @override
  String leaveTypeBackDays(int count) {
    return 'Up to $count days back';
  }

  @override
  String get leaveTypeBackUnlimited => 'No limit';

  @override
  String get holidaysTitle => 'Public holidays';

  @override
  String get holidaysIntro => 'These days are not deducted from leave.';

  @override
  String get holidaysEmpty => 'No public holiday recorded for this year.';

  @override
  String get holidaysPreviousYear => 'Previous year';

  @override
  String get holidaysNextYear => 'Next year';

  @override
  String get holidayAdd => 'Add a public holiday';

  @override
  String get holidayName => 'Name';

  @override
  String get holidayDate => 'Date';

  @override
  String get holidayHalfDay => 'Half day';

  @override
  String get holidayRemoveTitle => 'Delete this public holiday?';

  @override
  String get validationDaysInvalid =>
      'Enter a valid number of days, for example 2.5.';

  @override
  String get failureLeaveOwnBalance =>
      'Your balance must be adjusted by someone else.';

  @override
  String get failureLeaveTypeNameTaken =>
      'An absence type already has this name.';

  @override
  String get failureHolidayExists =>
      'A public holiday is already recorded on this date.';

  @override
  String get leaveMorning => 'morning';

  @override
  String get leaveAfternoon => 'afternoon';

  @override
  String get leaveFullDay => 'Full day';

  @override
  String get leaveTypeHidden => 'Absence';

  @override
  String get leaveTypeHiddenHint => 'The type of this absence is confidential.';

  @override
  String get leaveFromAfternoon => 'from the afternoon';

  @override
  String get leaveUntilNoon => 'until noon';

  @override
  String get leaveStartsAfternoon => 'Starts in the afternoon';

  @override
  String get leaveEndsNoon => 'Ends at noon';

  @override
  String get leaveComment => 'Message (optional)';

  @override
  String get leaveCommentHint =>
      'Read by your team leader, HR and the owner. Please leave out any medical detail.';

  @override
  String get leaveCommentForOther => 'Reason (visible to the employee)';

  @override
  String get leaveRecordSubmit => 'Record the absence';

  @override
  String get leaveImmediate =>
      'This absence will be recorded right away, with no approval to wait for.';

  @override
  String get leaveWaits => 'Your team leader, HR or the owner will decide.';

  @override
  String get leaveIssueNoDay =>
      'No day is counted on these dates (public holidays or uncounted days).';

  @override
  String get leaveIssueTooOld =>
      'These dates are too old for this absence type. Ask HR or the owner.';

  @override
  String get leaveIssueOverlap => 'An absence already exists on these dates.';

  @override
  String get leaveIssueBalance =>
      'The balance does not cover the whole absence.';

  @override
  String get leaveIssueBalanceBlocked =>
      'The balance is too low for this absence type. Another type may be possible, such as unpaid leave.';

  @override
  String get leaveIssueHours => 'Hours are already declared in this period.';

  @override
  String leaveAdviceAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count colleagues absent or asking for these dates:',
      one: '1 colleague absent or asking for these dates:',
    );
    return '$_temp0';
  }

  @override
  String get leaveAdvicePending => 'request pending';

  @override
  String leaveAdviceMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count others',
      one: 'and 1 other',
    );
    return '$_temp0';
  }

  @override
  String get leaveStatusDeclared => 'Declared';

  @override
  String get leaveStatusWithdrawn => 'Withdrawn';

  @override
  String get leaveWithdraw => 'Withdraw my request';

  @override
  String get leaveCancel => 'Cancel this absence';

  @override
  String get leaveCancelReason => 'Reason (kept in the history)';

  @override
  String get leaveCancelAsk =>
      'To cancel an approved absence, ask your team leader.';

  @override
  String get leaveEventSubmitted => 'Request sent';

  @override
  String get leaveEventDeclared => 'Absence declared';

  @override
  String get leaveEventRecorded => 'Absence recorded';

  @override
  String get leaveEventApproved => 'Request approved';

  @override
  String get leaveEventRejected => 'Request refused';

  @override
  String get leaveEventWithdrawn => 'Request withdrawn';

  @override
  String get leaveEventCancelled => 'Absence cancelled';

  @override
  String get leaveNoAbsence => 'No absence in the next 30 days.';

  @override
  String leavePendingDays(String days) {
    return '$days awaiting approval';
  }

  @override
  String get memberLeaveTitle => 'Leave and absences';

  @override
  String get memberLeaveRecord => 'Record an absence';

  @override
  String get memberLeaveEmpty => 'No absence recorded.';

  @override
  String homeLeaveToDecide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leave requests to review',
      one: '1 leave request to review',
    );
    return '$_temp0';
  }

  @override
  String get failureLeaveNotActionable =>
      'This request has just been handled or can no longer be cancelled.';

  @override
  String get failureLeaveOwnRequest =>
      'Your request must be handled by someone else.';

  @override
  String get leaveMoveDeparture => 'Balance on departure';

  @override
  String get leaveIssueMonthClosed =>
      'Hours for this month are already closed: let the person preparing payroll know.';

  @override
  String get yearEndTitle => 'Year end';

  @override
  String get yearEndIntro =>
      'All unused days carry over to the next year. You can decide on a maximum.';

  @override
  String yearEndBalances(int year) {
    return 'Balances on 31 December $year';
  }

  @override
  String get yearEndNotEnded =>
      'This year has not ended, or its last month has not been credited yet.';

  @override
  String get yearEndLimitTitle => 'Limit carry-over (optional)';

  @override
  String get yearEndKeep => 'Maximum days kept';

  @override
  String get yearEndLegalHint =>
      'Check the law and your contracts before removing earned days.';

  @override
  String get yearEndCompute => 'See who exceeds it';

  @override
  String get yearEndNobody => 'Nobody exceeds this maximum.';

  @override
  String get yearEndRemoved => 'Days to remove';

  @override
  String yearEndLine(String days, String removed) {
    return '$days on 31 December · $removed';
  }

  @override
  String get yearEndSpareHint =>
      'Turn a line off to let this person keep all their days.';

  @override
  String yearEndConfirmTitle(String days) {
    return 'Remove $days?';
  }

  @override
  String yearEndConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count employees are affected. They will see this and its reason.',
      one: 'One employee is affected. They will see this and its reason.',
    );
    return '$_temp0';
  }

  @override
  String get yearEndConfirmAction => 'Remove these days';

  @override
  String get formerMembersTitle => 'Former employees';

  @override
  String get formerMembersEmpty => 'No departure recorded.';

  @override
  String get departureTitle => 'Record a departure';

  @override
  String get departureDate => 'Last working day';

  @override
  String departurePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pending leave requests will be cancelled. Decide on them first if needed.',
      one: 'One pending leave request will be cancelled. Decide on it first if needed.',
    );
    return '$_temp0';
  }

  @override
  String departureFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count absences planned after this date will be cancelled and their days returned.',
      one: 'One absence planned after this date will be cancelled and its days returned.',
    );
    return '$_temp0';
  }

  @override
  String get departureBalance => 'Leave balance on departure';

  @override
  String get departureBalanceHint =>
      'Last month counted pro rata. Jobely does not pay this balance: settle it with your accountant.';

  @override
  String get departureHint =>
      'Access is cut immediately. The file, hours and leave are kept, and you can reinstate this person.';

  @override
  String get departureAction => 'Record the departure';

  @override
  String departureConfirmTitle(String name) {
    return '$name is leaving?';
  }

  @override
  String get departureConfirmMessage => 'Access will be cut and leave settled.';

  @override
  String departedOn(String date) {
    return 'Left on $date. File kept.';
  }

  @override
  String get departedNoDate => 'File archived before arrival.';

  @override
  String get restoreAction => 'Reinstate';

  @override
  String restoreConfirmTitle(String name) {
    return 'Reinstate $name?';
  }

  @override
  String get restoreConfirmMessage =>
      'The account gets basic employee access again. Absences cancelled on departure do not come back.';

  @override
  String closingPendingAbsences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leave requests are still pending for this month.',
      one: 'One leave request is still pending for this month.',
    );
    return '$_temp0';
  }

  @override
  String get closingAbsencesChanged =>
      'Absences for this month have changed since it was closed: check them before payroll.';

  @override
  String get failureDepartureSelf => 'You cannot record your own departure.';

  @override
  String get failureDepartureOwner =>
      'An owner\'s departure cannot be recorded this way.';

  @override
  String get rolesNobody => 'Nobody yet';

  @override
  String get rolesChoosePerson => 'Assign a responsibility';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get groupsManage => 'Groups and team leaders';

  @override
  String get groupsIntro =>
      'A team leader sees and approves the hours and absences of the people in their groups. The first approval is enough.';

  @override
  String get groupsEmpty => 'No group';

  @override
  String get groupsEmptyMessage =>
      'Bring together one or more people and give them one or more team leaders.';

  @override
  String get groupsLeadersDisabled =>
      'The “Team leader” responsibility is inactive: team leaders no longer have any rights.';

  @override
  String get groupAdd => 'Create a group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'Nobody',
    );
    return '$_temp0';
  }

  @override
  String get groupLeaders => 'Team leaders';

  @override
  String get groupLeadersHint =>
      'One or more people with an account. Without a team leader, HR and the owner approve.';

  @override
  String get groupLeadersChoose => 'Choose the team leaders';

  @override
  String get groupNoLeader => 'No team leader';

  @override
  String get groupMembers => 'People in the group';

  @override
  String get groupMembersHint => 'A person can be in several groups.';

  @override
  String get groupMembersChoose => 'Choose the people';

  @override
  String get groupMembersRequired => 'Choose at least one person.';

  @override
  String get groupClose => 'Close this group';

  @override
  String groupCloseTitle(String name) {
    return 'Close “$name”?';
  }

  @override
  String get groupCloseMessage =>
      'Rights given over this group stop immediately. Hours and absences already approved do not change.';

  @override
  String get roleTeamLeaderHint =>
      'Sees and approves the hours and absences of the people in their groups.';

  @override
  String get roleTypeAdd => 'Create a responsibility';

  @override
  String get roleTypeNameLabel => 'Responsibility name';

  @override
  String get roleTypeRights => 'What it allows';

  @override
  String get roleTypeRightsRequired => 'Tick at least one right.';

  @override
  String get roleTypeNoPay =>
      'Salaries and payroll stay reserved for payroll and finance managers.';

  @override
  String get roleRightHours => 'Review hours';

  @override
  String get roleRightHoursHint =>
      'Confirm, dispute, ask for a correction, enter hours for someone';

  @override
  String get roleRightLeave => 'Handle absences';

  @override
  String get roleRightLeaveHint =>
      'Approve, decline, cancel, enter for someone';

  @override
  String get roleRightEmployees => 'See employee files';

  @override
  String get roleRightEmployeesHint => 'Without salaries';

  @override
  String get roleRightActivities => 'Manage activities';

  @override
  String get roleRightActivitiesHint => 'For the whole company only';

  @override
  String get roleRightInvite => 'Invite employees';

  @override
  String get roleRightInviteHint =>
      'For the whole company only; also allows seeing employee files';

  @override
  String get roleHolders => 'Given to';

  @override
  String rolesMoreHolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count more people',
      one: 'See 1 more person',
    );
    return '$_temp0';
  }

  @override
  String roleNamesMore(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names and $count more',
      one: '$names and 1 more',
    );
    return '$_temp0';
  }

  @override
  String get roleWholeCompany => 'The whole company';

  @override
  String get roleExtent => 'Applies to';

  @override
  String get roleDisabled => 'Inactive';

  @override
  String get roleDisabledHint =>
      'Inactive: its rights are suspended. They come back if it is reactivated.';

  @override
  String get roleDisable => 'Deactivate';

  @override
  String get roleEnable => 'Reactivate';

  @override
  String roleDisableTitle(String name) {
    return 'Deactivate “$name”?';
  }

  @override
  String get roleDisableNobody =>
      'Nobody has it. It will no longer be offered.';

  @override
  String roleDisableHolders(String names) {
    return '$names: these rights stop immediately. They come back if you reactivate this responsibility.';
  }

  @override
  String get failureLeaderNoAccount =>
      'This person does not have an account yet. Send them an invitation first.';

  @override
  String get failureGroupNameTaken => 'A group already has this name.';

  @override
  String get failureRoleNameTaken => 'A responsibility already has this name.';

  @override
  String get failureRoleDisabled =>
      'This responsibility is inactive. Reactivate it first.';

  @override
  String get failureRoleWholeCompany =>
      'One of these rights covers the whole company: it cannot be given over a group.';

  @override
  String get auditActRoleTypeCreated => 'Responsibility created';

  @override
  String get auditActRoleTypeChanged => 'Responsibility rights changed';

  @override
  String get auditActRoleTypeDisabled => 'Responsibility deactivated';

  @override
  String get auditActRoleTypeEnabled => 'Responsibility reactivated';

  @override
  String get auditActGroupCreated => 'Group created';

  @override
  String get auditActGroupChanged => 'Group changed';

  @override
  String get auditActGroupArchived => 'Group closed';

  @override
  String get auditActGroupLeaderAdded => 'Team leader appointed';

  @override
  String get auditActGroupLeaderRemoved => 'Team leader removed';

  @override
  String get roleHrHint =>
      'Employees, hours, leave and month closing. Does not see salaries.';

  @override
  String get rolePayrollHint =>
      'Sees and sets pay, prepares payroll. Does not approve final amounts.';

  @override
  String get roleFinanceHint =>
      'Sees and sets pay, approves final amounts, manages the Jobely subscription.';

  @override
  String get employeeRolesTitle => 'Responsibilities';

  @override
  String get employeeRolesNote =>
      'Takes effect immediately. This person keeps their employee rights.';

  @override
  String get failureOwnerHasAllRights => 'The owner already has every right.';

  @override
  String get confirmPasswordTitle => 'Confirm your password';

  @override
  String get confirmPasswordMessage =>
      'This action is protected. You won\'t be asked again for 10 minutes.';

  @override
  String get compensationsTitle => 'Pay';

  @override
  String get compensationsUndefined => 'Not set yet';

  @override
  String get compensationsUndefinedHint =>
      'Nothing is mandatory: without pay details, a person does not appear in payroll.';

  @override
  String get compensationsNote =>
      'Amounts only appear when you open a file, and every view is logged.';

  @override
  String get compensationNote =>
      'Every view is logged. Jobely does not move any money: your company makes the payments.';

  @override
  String get compensationOwn => 'Your own pay must be set by someone else.';

  @override
  String get compensationEmpty => 'No pay set';

  @override
  String get compensationEmptyHint =>
      'Salary, hours, days, assignments or volunteering: choose what fits this person.';

  @override
  String get compensationAdd => 'Add pay';

  @override
  String get compensationChange => 'Change amount';

  @override
  String get compensationEnd => 'Stop';

  @override
  String get compensationEnded => 'Ended';

  @override
  String get compensationCancelled => 'Entered by mistake, never applied';

  @override
  String get compensationEndTitle => 'Stop this pay';

  @override
  String get compensationLastDay => 'Last day included';

  @override
  String get compensationMistake => 'Entered by mistake';

  @override
  String get compensationMistakeHint => 'It will not count for any day.';

  @override
  String get compensationCancelAction => 'Cancel this entry';

  @override
  String get compensationEndNote =>
      'Nothing is deleted: it stays visible in the history.';

  @override
  String get compensationHideHistory => 'Hide history';

  @override
  String get compensationType => 'How they are paid';

  @override
  String get compensationEffective => 'Starting from';

  @override
  String get compensationLabel => 'Details (optional)';

  @override
  String get compensationLabelHint => 'E.g. Kara site';

  @override
  String get compensationReason => 'Reason (optional)';

  @override
  String get failureCompensationEnded => 'This pay has ended: add a new one.';

  @override
  String get failureBeforeStart => 'This date is before the pay started.';

  @override
  String get payTypeMonthly => 'Monthly salary';

  @override
  String get payTypeMonthlyHint =>
      'The same amount each month, without counting hours.';

  @override
  String get payTypeHourly => 'Hourly';

  @override
  String get payTypeHourlyHint =>
      'Calculated from the month\'s approved hours.';

  @override
  String get payTypeDaily => 'Daily';

  @override
  String get payTypeDailyHint =>
      'You will enter the number of days each month.';

  @override
  String get payTypeMission => 'Per assignment';

  @override
  String get payTypeMissionHint =>
      'You will enter the number of assignments each month.';

  @override
  String get payTypeFixed => 'Fixed price';

  @override
  String get payTypeFixedHint => 'An agreed total, paid when you decide.';

  @override
  String get payTypeStipend => 'Allowance';

  @override
  String get payTypeStipendHint =>
      'A monthly amount, for example for an intern or a volunteer.';

  @override
  String get payTypeVolunteer => 'Volunteer';

  @override
  String get payTypeVolunteerHint =>
      'No amount. Their hours and absences can still be tracked.';

  @override
  String payPerMonth(String amount) {
    return '$amount per month';
  }

  @override
  String payPerHour(String amount) {
    return '$amount per hour';
  }

  @override
  String payPerDay(String amount) {
    return '$amount per day';
  }

  @override
  String payPerMission(String amount) {
    return '$amount per assignment';
  }

  @override
  String payInTotal(String amount) {
    return '$amount in total';
  }

  @override
  String compensationSince(String date) {
    return 'Since $date';
  }

  @override
  String compensationFrom(String date) {
    return 'From $date';
  }

  @override
  String compensationEndedOn(String date) {
    return 'Ended on $date';
  }

  @override
  String compensationNext(String amount, String date) {
    return '$amount from $date';
  }

  @override
  String compensationAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String compensationHistory(int count) {
    return 'History ($count)';
  }

  @override
  String get payTotal => 'Total to pay';

  @override
  String get payEstimate => 'Estimate';

  @override
  String get payRecap => 'Pay summary';

  @override
  String get payOwnEmpty => 'No approved pay yet';

  @override
  String get payOwnEmptyHint =>
      'Your pay will appear here once your company has approved it.';

  @override
  String payOwnValidatedOn(String date) {
    return 'Approved on $date';
  }

  @override
  String get payMonthTitle => 'Monthly payroll';

  @override
  String get payMonthNotEnded =>
      'This month is not over: amounts may still change.';

  @override
  String get payHoursNotClosed =>
      'This month\'s hours are not closed. You can still approve: any difference will be proposed the following month.';

  @override
  String get payMonthEmpty => 'Nothing to pay this month';

  @override
  String get payMonthEmptyHint => 'People with a pay arrangement appear here.';

  @override
  String get payMonthTotal => 'Month total';

  @override
  String get payMonthValidated => 'Approved';

  @override
  String payMonthProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get payMonthOthers => 'Nothing to pay';

  @override
  String get payMonthOthersHint =>
      'Volunteers, fixed prices with no payment this month, people without pay. Open a person to add a bonus or expenses.';

  @override
  String get payStatusOpen => 'To approve';

  @override
  String get payStatusReady => 'Ready';

  @override
  String get payStatusOutdated => 'To review';

  @override
  String get payStatusIncomplete => 'Incomplete';

  @override
  String get payStatusValidated => 'Approved';

  @override
  String payValidate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approve $count pays',
      one: 'Approve 1 pay',
    );
    return '$_temp0';
  }

  @override
  String payPrepare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark $count pays as ready',
      one: 'Mark 1 pay as ready',
    );
    return '$_temp0';
  }

  @override
  String payValidateTitle(int count) {
    return 'Approve $count pays?';
  }

  @override
  String payValidateOneTitle(String name) {
    return 'Approve $name\'s pay?';
  }

  @override
  String payValidateMessage(String amount, String month) {
    return '$month, total: $amount.\n\nAn approved pay no longer changes and the person can see it. Mistakes are corrected the following month. Jobely does not transfer any money.';
  }

  @override
  String get payValidateConfirm => 'Approve';

  @override
  String get payAlertQuantity =>
      'A quantity or hours still need to be entered.';

  @override
  String get payAlertSeveralHourly =>
      'Several hourly rates: split the hours between them.';

  @override
  String get payAlertNoHours => 'No approved hours this month.';

  @override
  String payAlertHoursPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours entries are not approved.',
      one: 'One hours entry is not approved.',
    );
    return '$_temp0';
  }

  @override
  String payAlertLeavePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count absence requests are pending.',
      one: 'One absence request is pending.',
    );
    return '$_temp0';
  }

  @override
  String payAlertOvertime(String duration) {
    return '$duration beyond the usual week, no premium calculated.';
  }

  @override
  String get payAlertFixedExceeded => 'The agreed fixed price is exceeded.';

  @override
  String get payAlertNegative => 'Deductions exceed what is due.';

  @override
  String get payAlertChangedSince => 'Data has changed since approval.';

  @override
  String payGap(String amount) {
    return 'Data has changed since approval: a difference of $amount will be proposed in a following month.';
  }

  @override
  String get payOutdated =>
      'Data has changed since this was prepared: review it, then mark it as ready again.';

  @override
  String get payReadOnly => 'You can view this pay but not change it.';

  @override
  String get paySheetEmpty => 'Nothing to pay this month';

  @override
  String get paySheetEmptyHint => 'You can add a bonus or an expense refund.';

  @override
  String get paySheetCompensation => 'View pay arrangement';

  @override
  String payPreparedBy(String name, String date) {
    return 'Marked as ready by $name on $date.';
  }

  @override
  String payValidatedBy(String name, String date) {
    return 'Approved by $name on $date.';
  }

  @override
  String get payValidatedNote =>
      'An approved pay no longer changes. Mistakes are corrected the following month.';

  @override
  String get payLineAbsence => 'Unpaid absence';

  @override
  String get payLineOvertime => 'Overtime';

  @override
  String get payLineAdjustment => 'Adjustment';

  @override
  String payLineAdjustmentOf(String month) {
    return 'Adjustment: $month';
  }

  @override
  String get payLineToFill => 'To enter';

  @override
  String payLineChanged(String amount) {
    return 'Changed · calculated: $amount';
  }

  @override
  String payLineDismissed(String amount) {
    return 'Difference of $amount dismissed';
  }

  @override
  String payPercentMore(String percent) {
    return '$percent% premium';
  }

  @override
  String payMissions(String count) {
    return 'Assignments: $count';
  }

  @override
  String payAbsenceDays(String days, String total) {
    return '$days out of $total working days';
  }

  @override
  String payProrata(String days, String total, String amount) {
    return '$days of $total working days · $amount for a full month';
  }

  @override
  String payFixedProgress(String agreed, String paid) {
    return 'Agreed: $agreed · already approved: $paid';
  }

  @override
  String get payLineDays => 'Number of days';

  @override
  String get payLineMissions => 'Number of assignments';

  @override
  String get payLineHours => 'Hours';

  @override
  String get payLineMinutes => 'Minutes';

  @override
  String get payLineZeroHint => 'Enter 0 to pay nothing on this line.';

  @override
  String get payLineFixedHint => 'Amount to pay this month, 0 for none.';

  @override
  String get payLineAbsenceHint =>
      'Amount to take off, without a sign. Enter 0 to take nothing off.';

  @override
  String get payReasonHint =>
      'The reason stays internal: the person does not see it.';

  @override
  String payLineReset(String amount) {
    return 'Back to calculated: $amount';
  }

  @override
  String get payLineErase => 'Clear entry';

  @override
  String get payLineRemove => 'Remove this line';

  @override
  String get payAdjustmentHint =>
      'Data for that month changed after approval. The difference is settled here unless you dismiss it.';

  @override
  String get payAdjustmentDismissed =>
      'You dismissed this difference: it will not be proposed again.';

  @override
  String get payAdjustmentDismiss => 'Dismiss this difference';

  @override
  String get payAdjustmentRestore => 'Restore this difference';

  @override
  String get payExtraAdd => 'Add a line';

  @override
  String get payExtraKind => 'Line type';

  @override
  String get payExtraBonus => 'Bonus';

  @override
  String get payExtraReimbursement => 'Expense refund';

  @override
  String get payExtraAdvance => 'Advance already paid';

  @override
  String get payExtraDeduction => 'Deduction';

  @override
  String get payExtraBonusHint => 'Added to the total.';

  @override
  String get payExtraReimbursementHint =>
      'Added to the total: money the person paid upfront.';

  @override
  String get payExtraAdvanceHint =>
      'Taken off the total: the person has already received it.';

  @override
  String get payExtraDeductionHint =>
      'Taken off the total. Check that the law and the contract allow it.';

  @override
  String get payExtraLabel => 'Label';

  @override
  String get payExtraLabelHint => 'E.g. year-end bonus';

  @override
  String get payExtraVisible => 'The person will see this label.';

  @override
  String get payExtraConfirm => 'Add';

  @override
  String get paySettingsTitle => 'Payroll settings';

  @override
  String get paySettingsEstimate => 'Show an estimate';

  @override
  String get paySettingsEstimateHint =>
      'Everyone sees an estimate of their pay for the current month, before approval.';

  @override
  String get paySettingsFourEyes => 'Two-person approval';

  @override
  String get paySettingsFourEyesHint =>
      'One person prepares, another approves.';

  @override
  String get paySettingsFourEyesOwner =>
      'One person prepares, another approves. Only the owner can change this.';

  @override
  String get paySettingsWeekly => 'Usual hours per week';

  @override
  String get paySettingsWeeklyHint =>
      'Beyond this, hours are flagged as overtime.';

  @override
  String get paySettingsPercent => 'Overtime premium, in % (optional)';

  @override
  String get paySettingsPercentHint =>
      'Leave empty to only flag them. Applies to people paid by the hour.';

  @override
  String get paySettingsInvalid =>
      'Check the numbers entered: 1 to 168 hours, 0 to 500%.';

  @override
  String get paySettingsNote =>
      'These settings do not change pays that are already approved.';

  @override
  String get failurePayValidated =>
      'This pay is already approved: it no longer changes.';

  @override
  String get failurePayChanged =>
      'Data has just changed. Review the pay, then approve again.';

  @override
  String get failurePayIncomplete =>
      'Some items must be completed before approval.';

  @override
  String get failurePayNotPrepared => 'This pay must be marked as ready first.';

  @override
  String get failurePaySecondPerson =>
      'You prepared this pay: someone else must approve it.';

  @override
  String get failurePayTooManyLines => 'Too many lines added this month.';

  @override
  String get payValidateThis => 'Approve this pay';

  @override
  String get payPrepareThis => 'Mark as ready';

  @override
  String get payWaitingOther =>
      'Another authorised person must now approve the pays marked as ready.';

  @override
  String payLineCurrent(String amount) {
    return 'Current amount: $amount';
  }

  @override
  String get payOwnTotal => 'Total';

  @override
  String get contributionsTitle => 'Contributions';

  @override
  String get contributionsNote =>
      'Jobely provides no rates: enter those of your country, checked with your social fund or accountant.';

  @override
  String get contributionsEmpty => 'No contributions';

  @override
  String get contributionsEmptyHint =>
      'Nothing is mandatory. Create the ones your company withholds or pays.';

  @override
  String get contributionsStopped => 'Stopped';

  @override
  String get contributionAdd => 'Add a contribution';

  @override
  String get contributionChange => 'Change';

  @override
  String contributionEmployee(String value) {
    return 'Employee: $value';
  }

  @override
  String contributionEmployer(String value) {
    return 'Company: $value';
  }

  @override
  String contributionPercent(String value) {
    return '$value%';
  }

  @override
  String contributionOn(String types) {
    return 'On: $types';
  }

  @override
  String get contributionBonuses => 'bonuses';

  @override
  String contributionCeilingOf(String amount) {
    return 'Ceiling: $amount per month';
  }

  @override
  String contributionExcept(String names) {
    return 'Except: $names';
  }

  @override
  String contributionSince(String month) {
    return 'Applied since: $month';
  }

  @override
  String contributionFrom(String month) {
    return 'From: $month';
  }

  @override
  String contributionStoppedFrom(String month) {
    return 'No longer applies from: $month';
  }

  @override
  String get contributionEndTitle => 'Stop this contribution';

  @override
  String get contributionEndMonth => 'First month it no longer applies';

  @override
  String get contributionMistakeHint => 'It will not count for any month.';

  @override
  String get contributionEndNote =>
      'Stopping is final, but nothing is deleted. Approved pay does not change.';

  @override
  String get contributionName => 'Contribution name';

  @override
  String get contributionNameHint => 'E.g. pension fund';

  @override
  String get contributionModePercent => 'Percentage';

  @override
  String get contributionModeFixed => 'Fixed amount';

  @override
  String get contributionModePercentHint => 'Calculated on the month\'s pay.';

  @override
  String get contributionModeFixedHint =>
      'The same amount every month, for each person concerned.';

  @override
  String get contributionShareEmployee => 'Share withheld from the employee';

  @override
  String get contributionShareEmployer => 'Share paid by the company';

  @override
  String get contributionShareHint => 'Fill in at least one of the two shares.';

  @override
  String get contributionCeiling => 'Monthly ceiling, optional';

  @override
  String get contributionCeilingHint =>
      'Beyond this amount of pay, nothing more is due.';

  @override
  String get contributionAppliesTo => 'Types of pay concerned';

  @override
  String get contributionIncludeBonuses => 'Also count bonuses';

  @override
  String get contributionIncludeBonusesHint =>
      'Only for a person who already has a type of pay concerned.';

  @override
  String get contributionBaseHint =>
      'The calculation includes overtime and unpaid absences, never reimbursements, advances or deductions.';

  @override
  String get contributionTypesRequired => 'Choose at least one type of pay.';

  @override
  String get contributionExcluded => 'People not concerned';

  @override
  String get contributionExcludedHint =>
      'Tick the people this contribution does not apply to.';

  @override
  String get contributionExcludedNone =>
      'None: it applies to everyone with a type of pay concerned.';

  @override
  String get contributionOwnExclusion =>
      'Only the owner can remove you from a contribution.';

  @override
  String get contributionFirstMonth => 'From the pay of';

  @override
  String get contributionFirstMonthHint =>
      'Approved pay keeps its contributions. To correct one, edit the contribution line of a following month.';

  @override
  String get failureContributionEnded => 'This contribution is stopped.';

  @override
  String get failureContributionNameTaken =>
      'A current contribution already has this name.';

  @override
  String get validationPercentInvalid =>
      'Between 0 and 100, at most 3 decimals.';

  @override
  String get validationNameInvalid => 'Letters, digits, simple punctuation.';

  @override
  String get payLineContribution => 'Contribution';

  @override
  String payPercentOf(String percent, String amount) {
    return '$percent% of $amount';
  }

  @override
  String payAdjustmentEmployee(String amount) {
    return 'Including withheld contributions: $amount';
  }

  @override
  String payAdjustmentEmployer(String amount) {
    return 'Company share, in addition: $amount';
  }

  @override
  String get payLineEmployerHint =>
      'Amount paid by the company, 0 for nothing.';

  @override
  String get payEmployerTitle => 'Paid by the company';

  @override
  String payEmployerHint(String amount) {
    return '$amount in addition to the total to pay. The person does not see this part.';
  }

  @override
  String get payContributionsDue => 'Contributions due';

  @override
  String get payContributionsDueHint =>
      'Calculated on the pay shown, approved or not. Jobely declares and pays nothing to the funds.';

  @override
  String get payContributionsAdjusted => 'Adjustments';

  @override
  String payContributionsWithheld(String amount) {
    return 'Employees: $amount';
  }

  @override
  String get payStatusToPay => 'To pay';

  @override
  String get payStatusPartial => 'Partly paid';

  @override
  String get payStatusPaid => 'Paid';

  @override
  String get payMonthPaid => 'Paid';

  @override
  String get payMonthRemaining => 'Still to pay';

  @override
  String get payoutsTitle => 'Payments';

  @override
  String get payoutsNone => 'No payment recorded to date.';

  @override
  String get payoutAllPaid => 'Everything has been paid.';

  @override
  String payoutRemaining(String amount) {
    return 'Still to pay: $amount';
  }

  @override
  String get payoutAdd => 'Record a payment';

  @override
  String get payoutAddSeveral => 'Record payments';

  @override
  String get payoutHint =>
      'Jobely does not send money: record here what your company has already paid.';

  @override
  String payoutTooMuch(String amount) {
    return 'At most $amount. Record any extra as an advance on next month\'s pay.';
  }

  @override
  String payoutTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get payoutDate => 'Payment date';

  @override
  String get payoutMethod => 'Payment method';

  @override
  String get payoutMethodHint => 'Choose';

  @override
  String get payoutCash => 'Cash';

  @override
  String get payoutBankTransfer => 'Bank transfer';

  @override
  String get payoutMobileMoney => 'Mobile money';

  @override
  String get payoutCheque => 'Cheque';

  @override
  String get payoutOther => 'Other';

  @override
  String get payoutReference => 'Reference (optional)';

  @override
  String get payoutVisible =>
      'The person will see the date, amount, method and reference.';

  @override
  String get payoutConfirm => 'Record as paid';

  @override
  String payoutBy(String name, String date) {
    return 'Recorded by $name on $date';
  }

  @override
  String get payoutCancel => 'Cancel this payment';

  @override
  String get payoutCancelTitle => 'Cancel this payment?';

  @override
  String get payoutCancelMessage =>
      'To correct an entry error. The payment stays visible here but no longer counts, and the person no longer sees it. No money is recovered.';

  @override
  String get payoutCancelReason => 'Reason (stays internal)';

  @override
  String payoutCancelledBy(String name, String date) {
    return 'Cancelled by $name on $date';
  }

  @override
  String get payRecapShare => 'Share the PDF';

  @override
  String get payExport => 'Export for the accountant';

  @override
  String get payExportHint =>
      'CSV file to open in a spreadsheet, with approved pay only. It contains salaries: choose carefully who you send it to.';

  @override
  String get payExportPays => 'Pay details';

  @override
  String get payExportPaysHint =>
      'One line per item: salary, bonus, contribution…';

  @override
  String get payExportPayoutsHint =>
      'One line per payment: date, method, reference.';

  @override
  String get failurePayNotValidated => 'This pay has not been approved yet.';

  @override
  String get failurePaymentChanged =>
      'A payment has just been recorded or cancelled. Check what is still to pay, then try again.';

  @override
  String get failurePayoutCancelled => 'This payment is already cancelled.';

  @override
  String get failurePayoutDate =>
      'The date must be between the start of the pay month and today.';

  @override
  String get failureNothingToExport => 'Nothing to export for this month.';

  @override
  String get notifHoursToReview => 'Hours to review';

  @override
  String get notifHoursDisputed => 'Your hours are disputed';

  @override
  String get notifHoursCorrection => 'Correction requested on your hours';

  @override
  String get notifHoursEntered => 'Hours entered for you';

  @override
  String get notifHoursChanged => 'Your hours were changed';

  @override
  String get notifLeaveRequested => 'Absence request to review';

  @override
  String get notifLeaveDeclared => 'Absence reported';

  @override
  String get notifLeaveWithdrawn => 'Absence request withdrawn';

  @override
  String get notifLeaveApproved => 'Your absence is approved';

  @override
  String get notifLeaveRejected => 'Your absence request is declined';

  @override
  String get notifLeaveCancelled => 'Your absence is cancelled';

  @override
  String get notifLeaveEntered => 'Absence entered for you';

  @override
  String get notifPayPrepared => 'Pay to approve';

  @override
  String get notifPayValidated => 'Your pay is available';

  @override
  String get notifPayPayout => 'A payment was recorded';

  @override
  String get notifManagerChanged => 'New team leader';

  @override
  String get notifMemberAssigned => 'Your team is growing';

  @override
  String get notifRoleGranted => 'New responsibility';

  @override
  String get notifInvitationAccepted => 'Invitation accepted';

  @override
  String get notifUnknown => 'News in Jobely';

  @override
  String get notifUnknownBody => 'Update the app to see the details.';

  @override
  String get notifUnread => 'Unread';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifShowMore => 'Show more';

  @override
  String notifBellUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String notifHoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get notifPhoneOff => 'Notifications are not shown on this phone.';

  @override
  String get notifPhoneEnable => 'Turn them on';

  @override
  String get notifPhoneSettings =>
      'Allow Jobely notifications in the phone settings.';

  @override
  String get notifCategoryReminder => 'Reminders';

  @override
  String get notifCategoryHoursHint =>
      'Hours to approve, to correct or entered for you';

  @override
  String get notifCategoryLeaveHint => 'Requests to handle and answers';

  @override
  String get notifCategoryPayrollHint =>
      'Pay available, payments, pay to approve';

  @override
  String get notifCategoryTeamHint => 'Team leader, groups, responsibilities';

  @override
  String get notifCategoryReminderHint => 'Only if your company sends them';

  @override
  String get notifSettingsTitle => 'Notification settings';

  @override
  String get notifSettingsIntro =>
      'Choose what alerts your phones. Everything stays visible in the notification list.';

  @override
  String get notifSettingsQuiet => 'Nothing rings between 8 pm and 7 am.';

  @override
  String get notifRemindHours => 'Remember to log your hours';

  @override
  String get notifRemindHoursReview => 'Hours are waiting for your approval';

  @override
  String get notifRemindLeaveReview =>
      'Absence requests are waiting for your answer';

  @override
  String get notifRemindMonth => 'Month to close';

  @override
  String notifLeaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
    );
    return '$_temp0';
  }

  @override
  String notifDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get remindersTitle => 'Company reminders';

  @override
  String get remindersRowHint => 'Hours, pending requests, month closing';

  @override
  String get remindersIntro =>
      'No reminder is sent until you choose it. A reminder never blocks anything.';

  @override
  String get remindersNever => 'Never';

  @override
  String get remindersHours => 'Hours not logged';

  @override
  String get remindersHoursHint => 'Remind people to log their hours.';

  @override
  String get remindersDaily => 'Every day';

  @override
  String get remindersWeekly => 'Every week';

  @override
  String get remindersDailyHint =>
      'To people with no hours or absence on the previous working day.';

  @override
  String get remindersWeeklyHint =>
      'At the start of the week, to people with missing days last week.';

  @override
  String get remindersExcluded => 'People without hours reminders';

  @override
  String get remindersExcludedHint =>
      'Tick people who do not count their hours: volunteers, part-time, flat rate…';

  @override
  String get remindersExcludedNone =>
      'None: everyone who logs hours is included.';

  @override
  String get remindersReview => 'Pending requests';

  @override
  String remindersAfterDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'After $days days',
      one: 'After 1 day',
    );
    return '$_temp0';
  }

  @override
  String get remindersReviewHint =>
      'To those who must approve hours or answer an absence, then at the same pace until it is done.';

  @override
  String get remindersClose => 'Month to close';

  @override
  String remindersFromDay(int day) {
    return 'From day $day';
  }

  @override
  String get remindersCloseHint =>
      'Once a month, to HR and the owner, if the previous month has hours and is not closed.';

  @override
  String get remindersHour => 'Sending time';

  @override
  String get remindersHourHint =>
      'Company time, working days only. A change made after this time applies from the next day.';

  @override
  String get remindersNote =>
      'Working days and public holidays are set in the leave settings. Everyone can silence reminders on their phones.';

  @override
  String mfaCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count recovery codes left.',
      one: 'You have 1 recovery code left.',
      zero: 'You have no recovery codes left. Get new ones.',
    );
    return '$_temp0';
  }

  @override
  String get failureMfaCodeRequired =>
      'This account is protected: also enter the code from your authenticator app.';

  @override
  String get failureMfaSetupRequired =>
      'Your company requires two-step verification. Turn it on to continue.';

  @override
  String get failureMfaAlreadyEnabled =>
      'Two-step verification is already on for this account.';

  @override
  String get failureMfaNotEnabled =>
      'Two-step verification is not on for this account.';

  @override
  String get failureMfaEnableFirst =>
      'First turn on two-step verification for your own account, from your profile.';

  @override
  String get failureMfaResetBySupport =>
      'This person also works for another company: they need to write to the Jobely team, from \"Contact us\".';

  @override
  String get failureCurrentDevice =>
      'This is the device you are using: use \"Sign out\" instead.';

  @override
  String get validationSecondFactor =>
      'Enter the 6-digit code, or a recovery code.';

  @override
  String get mfaCodeLabel => '6-digit code or recovery code';

  @override
  String get mfaRecoveryCodeLabel => 'Recovery code';

  @override
  String get mfaLoginTitle => 'Two-step verification';

  @override
  String get mfaLoginSubtitle =>
      'Open your authenticator app and enter the code shown for Jobely.';

  @override
  String get mfaLoginRecovery =>
      'Enter one of the recovery codes you saved when you turned this on. Each works only once.';

  @override
  String get mfaUseRecovery => 'Use a recovery code';

  @override
  String get mfaUseApp => 'Use my app';

  @override
  String get mfaLoginLost =>
      'No phone and no recovery codes? The company owner can reset your protection. If that is you, write to the Jobely team.';

  @override
  String get companyChoiceTitle => 'Choose the company';

  @override
  String get companyChoiceSubtitle =>
      'Your account belongs to several companies. To switch, sign out and sign in again.';

  @override
  String get mfaOn => 'On';

  @override
  String get mfaOff => 'Off';

  @override
  String get mfaAdvised =>
      'Recommended: you have access to sensitive information';

  @override
  String get mfaEnable => 'Turn on';

  @override
  String get mfaOffSubtitle =>
      'In addition to your password, a code shown by your phone is asked for at each new sign-in.';

  @override
  String get mfaOnSubtitle =>
      'Your account is protected: a code is asked for at each new sign-in.';

  @override
  String get mfaStepApp =>
      'Works with Google Authenticator, Microsoft Authenticator or a similar app, even offline';

  @override
  String get mfaStepLogin =>
      'The code is not asked for again while you stay signed in';

  @override
  String get mfaStepCodes =>
      'You are given recovery codes in case you lose your phone';

  @override
  String mfaDeadlineNotice(String date) {
    return 'Your company asks you to turn on two-step verification before $date.';
  }

  @override
  String get mfaRequiredNow =>
      'Your company requires two-step verification. Turn it on to regain access to Jobely.';

  @override
  String get mfaRenew => 'New recovery codes';

  @override
  String get mfaRenewHint => 'The current codes will stop working';

  @override
  String get mfaRenewMessage =>
      'Enter a code to get 10 new recovery codes. The old ones will stop working.';

  @override
  String get mfaDisable => 'Turn off';

  @override
  String get mfaDisableHint => 'The password alone will be enough again';

  @override
  String get mfaDisableMessage =>
      'Your account will be protected by your password only. Enter a code to confirm.';

  @override
  String get mfaDisabledDone => 'Two-step verification turned off';

  @override
  String get mfaLost =>
      'Changing phones? Turn the protection off and on again, or transfer it from your authenticator app.';

  @override
  String get mfaSetupTitle => 'Turn on two-step verification';

  @override
  String get mfaSetupSubtitle =>
      'Protection starts once the first code is accepted.';

  @override
  String get mfaSetupAdd => '1. Add Jobely to your app';

  @override
  String get mfaOpenApp => 'Open my app';

  @override
  String get mfaNoApp =>
      'No authenticator app was found. Install one (Google Authenticator, Microsoft Authenticator…), then try again.';

  @override
  String get mfaSetupOther =>
      'Or add this key by hand. Never share it with anyone.';

  @override
  String get mfaCopyKey => 'Copy the key';

  @override
  String get mfaKeyCopied => 'Key copied';

  @override
  String get mfaShowQr => 'QR code for another device';

  @override
  String get mfaHideQr => 'Hide the QR code';

  @override
  String get mfaQrLabel => 'QR code to scan with your authenticator app';

  @override
  String get mfaSetupCode => '2. Enter the code shown';

  @override
  String get mfaCodesTitle => 'Your recovery codes';

  @override
  String get mfaCodesSubtitle =>
      'They replace your phone if you lose it. Each works only once, and they will never be shown again.';

  @override
  String get mfaCodesCopy => 'Copy the codes';

  @override
  String get mfaCodesCopied =>
      'Codes copied. Keep them somewhere other than this phone.';

  @override
  String get mfaCodesSaved => 'I have stored these codes safely';

  @override
  String get mfaCodesDone => 'Finish';

  @override
  String get deviceUnknown => 'Unknown device';

  @override
  String get deviceCurrent => 'This device';

  @override
  String deviceSince(String date) {
    return 'Signed in since $date';
  }

  @override
  String deviceLastSeen(String date) {
    return 'Last used around $date';
  }

  @override
  String get deviceDisconnect => 'Sign out';

  @override
  String deviceDisconnectTitle(String name) {
    return 'Sign out \"$name\"?';
  }

  @override
  String get deviceDisconnectMessage =>
      'The password will be needed to sign in there again. This takes effect immediately.';

  @override
  String get devicesDisconnectOthers => 'Sign out all others';

  @override
  String get devicesSubtitle =>
      'The phones where your account is currently open.';

  @override
  String get devicesNote =>
      'Don\'t recognise a sign-in? Change your password: all other devices will be signed out.';

  @override
  String get loginsTitle => 'Recent sign-ins';

  @override
  String get loginsEmpty => 'No sign-in recorded yet.';

  @override
  String get loginSuccess => 'Sign-in';

  @override
  String get loginPassword => 'Wrong password';

  @override
  String get loginCode => 'Wrong code';

  @override
  String get loginRefused => 'Refused';

  @override
  String loginAddress(String ip) {
    return 'Internet address: $ip';
  }

  @override
  String get securityTitle => 'Company security';

  @override
  String get securitySubtitle =>
      'Who must protect their account with a code, in addition to the password.';

  @override
  String get securityOff => 'Recommended only';

  @override
  String get securityOffHint => 'Everyone chooses';

  @override
  String get securitySensitive => 'Required for sensitive access';

  @override
  String get securitySensitiveHint => 'Owner, payroll and finance managers';

  @override
  String get securityAll => 'Required for everyone';

  @override
  String get securityAllHint => 'All the company\'s accounts';

  @override
  String get securityDelay =>
      'Those concerned are notified and have 7 days to turn it on. After that, Jobely will not open without it.';

  @override
  String get securityMembers => 'Team members';

  @override
  String securityBefore(String date) {
    return 'To turn on before $date';
  }

  @override
  String get securityMembersNote =>
      'A team member lost their phone and recovery codes? Tap their name to reset their protection, after checking that the request really comes from them.';

  @override
  String get securityReset => 'Reset';

  @override
  String securityResetTitle(String name) {
    return 'Reset protection for $name?';
  }

  @override
  String get securityResetMessage =>
      'Their password alone will be enough to sign in until they turn it on again. The person is notified, and the action is recorded in the log.';

  @override
  String securityResetDone(String name) {
    return 'Protection reset for $name';
  }

  @override
  String get notifNewLogin => 'New sign-in to your account';

  @override
  String get notifNewLoginBody =>
      'If this wasn\'t you, sign that device out and change your password.';

  @override
  String get notifMfaRequired => 'Two-step verification requested';

  @override
  String get notifMfaRequiredBody =>
      'Your company asks you to turn it on within 7 days.';

  @override
  String get notifMfaReset => 'Two-step verification reset';

  @override
  String get notifMfaResetBody =>
      'Your password alone is enough again. Turn the protection back on as soon as you can.';

  @override
  String get auditCategoryAll => 'All';

  @override
  String get auditCategoryLeave => 'Leave';

  @override
  String get auditCategoryTeam => 'Team';

  @override
  String get auditSystem => 'Automatic or Jobely team';

  @override
  String auditAbout(String name) {
    return 'About $name';
  }

  @override
  String get auditDenied => 'Denied';

  @override
  String get auditActOther => 'Other operation';

  @override
  String get auditActAccessDenied => 'Access denied';

  @override
  String get auditActAccountCredentialsChanged => 'Password changed';

  @override
  String get auditActAccountCredentialsReset => 'Password reset by email';

  @override
  String get auditActAccountEmailVerified => 'Email address verified';

  @override
  String get auditActAccountMfaEnabled => 'Two-step verification turned on';

  @override
  String get auditActAccountMfaDisabled => 'Two-step verification turned off';

  @override
  String get auditActAccountMfaReset => 'Two-step verification reset';

  @override
  String get auditActAccountRecoveryCodesRenewed => 'Recovery codes renewed';

  @override
  String get auditActAccountDeviceDisconnected => 'Device signed out';

  @override
  String get auditActSecurityMfaPolicyChanged =>
      'Two-step verification rule changed';

  @override
  String get auditActRolesChanged => 'Responsibilities changed';

  @override
  String get auditActCompensationView => 'Compensation viewed';

  @override
  String get auditActCompensationCreated => 'Compensation added';

  @override
  String get auditActCompensationChanged => 'Compensation changed';

  @override
  String get auditActCompensationEnded => 'Compensation ended';

  @override
  String get auditActPayrollContributionCreated => 'Contribution created';

  @override
  String get auditActPayrollContributionChanged => 'Contribution changed';

  @override
  String get auditActPayrollContributionEnded => 'Contribution ended';

  @override
  String get auditActPayrollSettingsChanged => 'Pay settings changed';

  @override
  String get auditActPayrollMonthView => 'Monthly pay viewed';

  @override
  String get auditActPayrollMonthPrepared => 'Monthly pay prepared';

  @override
  String get auditActPayrollSheetView => 'Pay details viewed';

  @override
  String get auditActPayrollLineChanged => 'Pay line changed';

  @override
  String get auditActPayrollValidated => 'Pay approved';

  @override
  String get auditActPayrollPayoutRecorded => 'Payment recorded';

  @override
  String get auditActPayrollPayoutCancelled => 'Payment cancelled';

  @override
  String get auditActPayrollRecapDownloaded => 'Pay summary downloaded';

  @override
  String get auditActPayrollExported => 'Pay exported';

  @override
  String get auditActTimeEntryDeclare => 'Hours entered for a team member';

  @override
  String get auditActTimeEntryCorrect => 'Hours corrected for a team member';

  @override
  String get auditActTimeEntryCancel => 'Hours cancelled for a team member';

  @override
  String get auditActTimeEntryMaintain => 'Hours kept after a dispute';

  @override
  String get auditActTimeEntrySelfConfirm => 'Own hours approved';

  @override
  String get auditActTimePeriodClose => 'Month closed';

  @override
  String get auditActTimePeriodReopen => 'Month reopened';

  @override
  String get auditActReportsExported => 'Hours and absences exported';

  @override
  String get auditActWorkCategoryCreate => 'Activity created';

  @override
  String get auditActWorkCategoryUpdate => 'Activity updated';

  @override
  String get auditActLeaveRecord => 'Absence recorded';

  @override
  String get auditActLeaveSelfDecide => 'Own request decided';

  @override
  String get auditActLeaveCancel => 'Absence cancelled';

  @override
  String get auditActLeaveBalanceAdjust => 'Leave balance adjusted';

  @override
  String get auditActLeaveCarryOverLimit => 'Year-end carry-over limited';

  @override
  String get auditActLeaveHolidayAdd => 'Public holiday added';

  @override
  String get auditActLeaveHolidayRemove => 'Public holiday removed';

  @override
  String get auditActLeavePolicyUpdate => 'Leave rules changed';

  @override
  String get auditActLeaveTypeCreate => 'Absence type created';

  @override
  String get auditActLeaveTypeUpdate => 'Absence type changed';

  @override
  String get auditActEmployeeCreated => 'Team member added';

  @override
  String get auditActEmployeeUpdated => 'Record changed';

  @override
  String get auditActEmployeeArchived => 'Departure recorded';

  @override
  String get auditActEmployeeRestored => 'Team member reinstated';

  @override
  String get auditActEmployeeManagerChanged => 'Manager changed';

  @override
  String get auditActInvitationCreated => 'Invitation sent';

  @override
  String get auditActInvitationEmailFailed => 'Invitation email not sent';

  @override
  String get auditActInvitationRevoked => 'Invitation cancelled';

  @override
  String get auditActInvitationAccepted => 'Invitation accepted';

  @override
  String get auditActInvitationTemporaryAccessRenewed =>
      'Temporary access renewed';

  @override
  String get auditActRemindersUpdate => 'Reminders changed';

  @override
  String get auditActPaymentStarted => 'Payment started';

  @override
  String get auditActSubscriptionStart => 'Subscription chosen';

  @override
  String get auditActSubscriptionKeep => 'Plan kept';

  @override
  String get auditActSubscriptionUpgrade => 'Plan upgraded';

  @override
  String get auditActSubscriptionSchedule => 'Plan change scheduled';

  @override
  String get auditActSubscriptionRenewal => 'Renewal requested';

  @override
  String get auditActSubscriptionCancel => 'Subscription end requested';

  @override
  String get auditActSubscriptionResume => 'Subscription resumed';

  @override
  String get auditActCompanyProvisioned => 'Company created';

  @override
  String get profileExportHint => 'A PDF of your data, including your pay';

  @override
  String get profileRectificationHint => 'Have incorrect information fixed';

  @override
  String get validationUnchanged =>
      'Enter a value different from the current one.';

  @override
  String get dataOwnIntro =>
      'Tap the information to fix and enter the right value. Your file changes as soon as the request is accepted.';

  @override
  String get dataFileTitle => 'My file';

  @override
  String get dataFieldJobTitle => 'Job title';

  @override
  String get dataFieldWorkEmail => 'Work email';

  @override
  String get dataFieldWorkPhone => 'Work phone';

  @override
  String get dataFieldEmployeeNumber => 'Employee number';

  @override
  String get dataFieldHiredOn => 'Hire date';

  @override
  String get dataFieldOther => 'Other information';

  @override
  String get dataFieldOtherHint => 'Hours, absences, pay…';

  @override
  String get dataNotSet => 'Not provided';

  @override
  String get dataMyRequests => 'My requests';

  @override
  String get dataMyRequestsEmpty => 'No requests yet.';

  @override
  String get dataStatusPending => 'Pending';

  @override
  String get dataStatusAccepted => 'Accepted';

  @override
  String get dataStatusHandled => 'Handled';

  @override
  String get dataStatusRefused => 'Refused';

  @override
  String get dataStatusWithdrawn => 'Withdrawn';

  @override
  String get dataCurrentValue => 'Current value';

  @override
  String get dataNewValue => 'Right value';

  @override
  String get dataRequestedValue => 'Requested value';

  @override
  String get dataToClear => 'To be cleared';

  @override
  String get dataClearHint => 'Leave empty to have this information cleared.';

  @override
  String get dataClearDate => 'Clear the date';

  @override
  String get dataMessageOptional => 'Details (optional)';

  @override
  String get dataMessageLabel => 'What needs fixing?';

  @override
  String get dataOtherIntro =>
      'Say what is incorrect and what it should say instead, with the date, absence or pay concerned.';

  @override
  String get dataSend => 'Send the request';

  @override
  String get dataSent => 'Request sent.';

  @override
  String dataAnswerBefore(String date) {
    return 'Answer expected before $date';
  }

  @override
  String dataAnswerLate(String date) {
    return 'Overdue: answer expected before $date';
  }

  @override
  String dataHandledBy(String name, String date) {
    return 'By $name, on $date';
  }

  @override
  String get dataTeamTitle => 'Correction requests';

  @override
  String get dataToHandle => 'To handle';

  @override
  String get dataHandled => 'Closed';

  @override
  String get dataToHandleEmpty => 'No requests to handle.';

  @override
  String get dataHandledEmpty => 'No closed requests.';

  @override
  String get dataAccept => 'Accept';

  @override
  String get dataAcceptTitle => 'Update the file?';

  @override
  String dataAcceptMessage(
    String name,
    String field,
    String current,
    String value,
  ) {
    return '$name · $field: “$current” becomes “$value”.';
  }

  @override
  String dataAcceptClear(String name, String field, String current) {
    return '$name · $field: “$current” will be cleared.';
  }

  @override
  String get dataMarkHandled => 'Mark as handled';

  @override
  String get dataMarkHandledHint =>
      'First fix the hours, absence or pay concerned on its own screen.';

  @override
  String get dataMarkHandledLabel => 'What you did (the person will read it)';

  @override
  String get dataRefuseReason => 'Reason (the person will read it)';

  @override
  String get dataOwnNote =>
      'This is your request: someone else must handle it.';

  @override
  String get dataArchivedNote =>
      'This person has left: their file no longer changes, the request can only be refused.';

  @override
  String homeDataRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrections to handle',
      one: '1 correction to handle',
    );
    return '$_temp0';
  }

  @override
  String get failureEmployeeNumberTaken =>
      'This employee number already belongs to someone else.';

  @override
  String get failureDataRequestClosed => 'This request is already closed.';

  @override
  String get failureDataRequestPending =>
      'A request is already pending for this information.';

  @override
  String get notifDataRequested => 'Correction requested';

  @override
  String get notifDataAnswered => 'Answer to your correction request';

  @override
  String get auditActAccountDataExported => 'Personal data exported';

  @override
  String get auditActDataRequestCreated => 'Correction requested';

  @override
  String get auditActDataRequestWithdrawn => 'Correction request withdrawn';

  @override
  String get auditActDataRequestAccepted => 'Correction accepted';

  @override
  String get auditActDataRequestRefused => 'Correction refused';

  @override
  String get termsTitle => 'Terms of use';

  @override
  String get activateAcceptTexts =>
      'I accept Jobely\'s terms of use and have read its privacy policy.';

  @override
  String get companyLegalAgreement =>
      'By creating your company, you accept the terms of use and confirm that you have read the privacy policy.';

  @override
  String get failureLegalTextChanged =>
      'The terms of use or the privacy policy have just changed. Read them again, then confirm.';

  @override
  String get failureCompanyDeletionPlanned =>
      'The company is going to be deleted: cancel the deletion before paying.';

  @override
  String get failureDeletionChanged =>
      'The effects of the deletion have just changed. Read them again before confirming.';

  @override
  String get deletionTitle => 'Delete my account';

  @override
  String get deletionDone => 'Your account is deleted.';

  @override
  String get deletionCancel => 'Cancel the deletion';

  @override
  String get deletionSchedule => 'Schedule the deletion';

  @override
  String get deletionAccountErased =>
      'Your email address, password, devices, notifications and conversations with Jobe are erased right away.';

  @override
  String deletionAccountKept(String company) {
    return 'Your file, hours, absences and pay stay with $company, which needs them for its records.';
  }

  @override
  String get deletionAccountNotified => 'HR and the owner are notified.';

  @override
  String get deletionAccountFinal =>
      'This is permanent. To come back, you will need a new invitation.';

  @override
  String deletionCompanyTitle(String company) {
    return 'Delete my account and $company';
  }

  @override
  String deletionCompanyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You are the only owner: the company is deleted with your account. This affects $count people.',
      one: 'You are the only owner: the company is deleted with your account.',
    );
    return '$_temp0';
  }

  @override
  String deletionCompanyDelay(int days) {
    return 'For $days days, everything keeps working and you can cancel.';
  }

  @override
  String get deletionCompanyNotified =>
      'Everyone is notified today, so they can keep a copy of their data.';

  @override
  String get deletionCompanyErased =>
      'Then everything is erased: files, hours, absences, pay and accounts.';

  @override
  String get deletionCompanyInvoices =>
      'Only the company name and its invoices are kept, for accounting.';

  @override
  String get deletionCompanyPayments =>
      'No payment can be made until then. A period already paid for is not refunded.';

  @override
  String get deletionPlannedTitle => 'Deletion planned';

  @override
  String deletionPlannedText(String company, String date) {
    return 'Your account and all data of $company will be erased on $date. Until then, everything works and you can cancel.';
  }

  @override
  String deletionNotice(String company, String date) {
    return 'The company $company will be deleted from Jobely on $date, along with the whole team\'s data.';
  }

  @override
  String get notifAccountDeleted => 'Account deleted by its holder';

  @override
  String get notifCompanyDeletion => 'The company is going to be deleted';

  @override
  String notifCompanyDeletionBody(String date) {
    return 'Planned for $date. Export your data before then.';
  }

  @override
  String get notifCompanyDeletionCancelled => 'Company deletion cancelled';

  @override
  String get notifCompanyDeletionCancelledBody => 'Nothing is erased.';

  @override
  String get auditActCompanyDeletionPlanned => 'Company deletion requested';
}
