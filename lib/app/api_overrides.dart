import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/network/api_config.dart';
import 'package:jobely/core/network/device_label.dart';
import 'package:jobely/core/network/token_store.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/features/account_deletion/data/api_account_deletion_repository.dart';
import 'package:jobely/features/account_deletion/presentation/providers/account_deletion_providers.dart';
import 'package:jobely/features/assistant/data/api_assistant_repository.dart';
import 'package:jobely/features/assistant/presentation/providers/assistant_providers.dart';
import 'package:jobely/features/attendance/data/api_attendance_repository.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/audit/data/api_audit_repository.dart';
import 'package:jobely/features/audit/presentation/providers/audit_providers.dart';
import 'package:jobely/features/authentication/data/api_auth_repository.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/billing_admin/data/api_billing_repository.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/companies/data/api_company_repository.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:jobely/features/leave/data/api_leave_repository.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/legal/data/api_legal_repository.dart';
import 'package:jobely/features/legal/presentation/providers/legal_providers.dart';
import 'package:jobely/features/notifications/data/api_notification_repository.dart';
import 'package:jobely/features/notifications/data/firebase_push_messaging.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';
import 'package:jobely/features/notifications/presentation/providers/push_providers.dart';
import 'package:jobely/features/payroll/data/api_compensation_repository.dart';
import 'package:jobely/features/payroll/data/api_contribution_repository.dart';
import 'package:jobely/features/payroll/data/api_payroll_repository.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/contribution_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/personal_data/data/api_personal_data_repository.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';
import 'package:jobely/features/profile/data/api_profile_repository.dart';
import 'package:jobely/features/profile/presentation/providers/profile_providers.dart';
import 'package:jobely/features/roles/data/api_role_repository.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/security/data/api_security_repository.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/data/api_subscription_repository.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/support/data/api_support_repository.dart';
import 'package:jobely/features/support/presentation/providers/support_providers.dart';
import 'package:jobely/features/team/data/api_team_repository.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/features/team_invitations/data/api_invitation_repository.dart';
import 'package:jobely/features/team_invitations/presentation/providers/invitation_providers.dart';
import 'package:url_launcher/url_launcher.dart';

/// Relie les dépôts à l'API. Les modules absents de l'API gardent leur dépôt
/// « non configuré » et s'affichent comme « bientôt disponibles ».
/// [client] remplace la connexion réelle (tests).
List<Override> apiOverrides({ApiClient? client}) => <Override>[
  apiClientProvider.overrideWith(
    (Ref ref) =>
        client ??
        ApiClient(
          baseUrl: ApiConfig.baseUrl,
          tokens: const SecureTokenStore(),
          onSessionExpired: () => ref.read(sessionProvider.notifier).signOut(),
          onSubscriptionInactive: () =>
              ref.read(sessionProvider.notifier).restrictBilling(),
          onMfaRequired: () => ref.read(sessionProvider.notifier).requireMfa(),
          readDeviceLabel: readDeviceLabel,
          readLanguage: () => ref.read(appLanguageProvider),
        ),
  ),
  authRepositoryProvider.overrideWith(
    (Ref ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
  ),
  companyRepositoryProvider.overrideWith(
    (Ref ref) => ApiCompanyRepository(ref.watch(apiClientProvider)),
  ),
  subscriptionRepositoryProvider.overrideWith(
    (Ref ref) => ApiSubscriptionRepository(
      ref.watch(apiClientProvider),
      openUrl: _openPaymentPage,
      onPaid: _closePaymentPage,
    ),
  ),
  attendanceRepositoryProvider.overrideWith(
    (Ref ref) => ApiAttendanceRepository(ref.watch(apiClientProvider)),
  ),
  leaveRepositoryProvider.overrideWith(
    (Ref ref) => ApiLeaveRepository(ref.watch(apiClientProvider)),
  ),
  teamRepositoryProvider.overrideWith((Ref ref) {
    final ApiClient api = ref.watch(apiClientProvider);
    return ApiTeamRepository(api, ApiAttendanceRepository(api));
  }),
  notificationRepositoryProvider.overrideWith(
    (Ref ref) => ApiNotificationRepository(ref.watch(apiClientProvider)),
  ),
  if (client == null)
    pushMessagingProvider.overrideWith((Ref ref) => FirebasePushMessaging()),
  roleRepositoryProvider.overrideWith(
    (Ref ref) => ApiRoleRepository(ref.watch(apiClientProvider)),
  ),
  compensationRepositoryProvider.overrideWith(
    (Ref ref) => ApiCompensationRepository(ref.watch(apiClientProvider)),
  ),
  contributionRepositoryProvider.overrideWith(
    (Ref ref) => ApiContributionRepository(ref.watch(apiClientProvider)),
  ),
  payrollRepositoryProvider.overrideWith(
    (Ref ref) => ApiPayrollRepository(ref.watch(apiClientProvider)),
  ),
  billingAdminRepositoryProvider.overrideWith(
    (Ref ref) => ApiBillingAdminRepository(ref.watch(apiClientProvider)),
  ),
  invitationRepositoryProvider.overrideWith(
    (Ref ref) => ApiInvitationRepository(ref.watch(apiClientProvider)),
  ),
  legalRepositoryProvider.overrideWith(
    (Ref ref) => ApiLegalRepository(ref.watch(apiClientProvider)),
  ),
  supportRepositoryProvider.overrideWith(
    (Ref ref) =>
        ApiSupportRepository(ref.watch(apiClientProvider), openUrl: _openMail),
  ),
  securityRepositoryProvider.overrideWith(
    (Ref ref) => ApiSecurityRepository(ref.watch(apiClientProvider)),
  ),
  auditRepositoryProvider.overrideWith(
    (Ref ref) => ApiAuditRepository(ref.watch(apiClientProvider)),
  ),
  assistantRepositoryProvider.overrideWith(
    (Ref ref) => ApiAssistantRepository(ref.watch(apiClientProvider)),
  ),
  accountDeletionRepositoryProvider.overrideWith(
    (Ref ref) => ApiAccountDeletionRepository(ref.watch(apiClientProvider)),
  ),
  personalDataRepositoryProvider.overrideWith(
    (Ref ref) => ApiPersonalDataRepository(ref.watch(apiClientProvider)),
  ),
  profileRepositoryProvider.overrideWith(
    (Ref ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
  ),
];

/// Navigateur de l'appareil, qui montre l'adresse du prestataire.
Future<bool> _openPaymentPage(Uri url) async {
  if (!url.isScheme('https') && !(kDebugMode && url.isScheme('http'))) {
    return false;
  }
  try {
    return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
  } on Exception {
    return false;
  }
}

/// Messagerie de l'appareil : l'utilisateur relit et envoie lui-même.
Future<bool> _openMail(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}

Future<void> _closePaymentPage() async {
  if (await supportsCloseForLaunchMode(LaunchMode.inAppBrowserView)) {
    await closeInAppWebView();
  }
}
