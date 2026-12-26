import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/dev/demo/demo_account_repositories.dart';
import 'package:jobely/dev/demo/demo_security_repository.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/dev/demo/demo_work_repositories.dart';
import 'package:jobely/features/account_deletion/presentation/providers/account_deletion_providers.dart';
import 'package:jobely/features/assistant/presentation/providers/assistant_providers.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/audit/presentation/providers/audit_providers.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:jobely/features/home/presentation/providers/home_providers.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/legal/presentation/providers/legal_providers.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/contribution_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';
import 'package:jobely/features/profile/presentation/providers/profile_providers.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/support/presentation/providers/support_providers.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/features/team_invitations/presentation/providers/invitation_providers.dart';

/// Branche tous les dépôts fictifs (mode démo). Chaque dépôt réel remplacera
/// son équivalent en surchargeant le même provider.
List<Override> demoOverrides() => <Override>[
  sessionProvider.overrideWith(DemoSessionNotifier.new),
  authRepositoryProvider.overrideWith((Ref r) => DemoAuthRepository(r)),
  companyRepositoryProvider.overrideWith((Ref r) => DemoCompanyRepository(r)),
  subscriptionRepositoryProvider.overrideWith(
    (Ref r) => DemoSubscriptionRepository(r),
  ),
  invitationRepositoryProvider.overrideWith(
    (Ref r) => DemoInvitationRepository(r),
  ),
  legalRepositoryProvider.overrideWith((Ref r) => DemoLegalRepository(r)),
  supportRepositoryProvider.overrideWith((Ref r) => DemoSupportRepository(r)),
  attendanceRepositoryProvider.overrideWith(
    (Ref r) => DemoAttendanceRepository(r),
  ),
  leaveRepositoryProvider.overrideWith((Ref r) => DemoLeaveRepository(r)),
  compensationRepositoryProvider.overrideWith(
    (Ref r) => DemoCompensationRepository(r),
  ),
  contributionRepositoryProvider.overrideWith(
    (Ref r) => DemoContributionRepository(r),
  ),
  payrollRepositoryProvider.overrideWith((Ref r) => DemoPayrollRepository(r)),
  homeRepositoryProvider.overrideWith((Ref r) => DemoHomeRepository(r)),
  notificationRepositoryProvider.overrideWith(
    (Ref r) => DemoNotificationRepository(r),
  ),
  accountDeletionRepositoryProvider.overrideWith(
    (Ref r) => DemoAccountDeletionRepository(r),
  ),
  personalDataRepositoryProvider.overrideWith(
    (Ref r) => DemoPersonalDataRepository(r),
  ),
  profileRepositoryProvider.overrideWith((Ref r) => DemoProfileRepository(r)),
  teamRepositoryProvider.overrideWith((Ref r) => DemoTeamRepository(r)),
  assistantRepositoryProvider.overrideWith(
    (Ref r) => DemoAssistantRepository(r),
  ),
  roleRepositoryProvider.overrideWith((Ref r) => DemoRoleRepository(r)),
  billingAdminRepositoryProvider.overrideWith(
    (Ref r) => DemoBillingAdminRepository(r),
  ),
  auditRepositoryProvider.overrideWith((Ref r) => DemoAuditRepository(r)),
  securityRepositoryProvider.overrideWith((Ref r) => DemoSecurityRepository(r)),
];
