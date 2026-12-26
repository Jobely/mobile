import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/widgets/app_nav_shell.dart';
import 'package:jobely/dev/dev_config.dart';
import 'package:jobely/dev/dev_gallery_page.dart';
import 'package:jobely/features/account_deletion/presentation/pages/delete_account_page.dart';
import 'package:jobely/features/assistant/presentation/pages/assistant_page.dart';
import 'package:jobely/features/attendance/presentation/pages/declare_hours_page.dart';
import 'package:jobely/features/attendance/presentation/pages/hours_entry_page.dart';
import 'package:jobely/features/attendance/presentation/pages/hours_history_page.dart';
import 'package:jobely/features/attendance/presentation/pages/month_closing_page.dart';
import 'package:jobely/features/attendance/presentation/pages/work_categories_page.dart';
import 'package:jobely/features/audit/presentation/pages/audit_page.dart';
import 'package:jobely/features/authentication/presentation/pages/activate_account_page.dart';
import 'package:jobely/features/authentication/presentation/pages/change_email_page.dart';
import 'package:jobely/features/authentication/presentation/pages/change_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/company_choice_page.dart';
import 'package:jobely/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/login_page.dart';
import 'package:jobely/features/authentication/presentation/pages/password_updated_page.dart';
import 'package:jobely/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:jobely/features/authentication/presentation/pages/second_factor_page.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_code_page.dart';
import 'package:jobely/features/authentication/presentation/pages/verify_email_page.dart';
import 'package:jobely/features/authentication/presentation/pages/welcome_page.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/billing_admin/presentation/pages/billing_restricted_page.dart';
import 'package:jobely/features/billing_admin/presentation/pages/subscription_admin_page.dart';
import 'package:jobely/features/companies/presentation/pages/create_company_page.dart';
import 'package:jobely/features/home/presentation/pages/home_page.dart';
import 'package:jobely/features/leave/presentation/pages/holidays_page.dart';
import 'package:jobely/features/leave/presentation/pages/leave_request_page.dart';
import 'package:jobely/features/leave/presentation/pages/leave_settings_page.dart';
import 'package:jobely/features/leave/presentation/pages/leave_type_page.dart';
import 'package:jobely/features/leave/presentation/pages/member_leave_page.dart';
import 'package:jobely/features/leave/presentation/pages/my_leave_page.dart';
import 'package:jobely/features/leave/presentation/pages/request_leave_page.dart';
import 'package:jobely/features/leave/presentation/pages/team_leave_page.dart';
import 'package:jobely/features/leave/presentation/pages/year_end_page.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/presentation/pages/legal_text_page.dart';
import 'package:jobely/features/notifications/presentation/pages/notification_settings_page.dart';
import 'package:jobely/features/notifications/presentation/pages/notifications_page.dart';
import 'package:jobely/features/notifications/presentation/pages/reminders_page.dart';
import 'package:jobely/features/payroll/presentation/pages/compensation_form_page.dart';
import 'package:jobely/features/payroll/presentation/pages/compensations_page.dart';
import 'package:jobely/features/payroll/presentation/pages/contribution_form_page.dart';
import 'package:jobely/features/payroll/presentation/pages/contributions_page.dart';
import 'package:jobely/features/payroll/presentation/pages/member_compensation_page.dart';
import 'package:jobely/features/payroll/presentation/pages/pay_month_page.dart';
import 'package:jobely/features/payroll/presentation/pages/pay_sheet_page.dart';
import 'package:jobely/features/payroll/presentation/pages/payroll_page.dart';
import 'package:jobely/features/payroll/presentation/pages/payroll_settings_page.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/presentation/pages/data_requests_page.dart';
import 'package:jobely/features/personal_data/presentation/pages/new_data_request_page.dart';
import 'package:jobely/features/personal_data/presentation/pages/own_data_page.dart';
import 'package:jobely/features/profile/presentation/pages/profile_page.dart';
import 'package:jobely/features/roles/presentation/pages/employee_roles_page.dart';
import 'package:jobely/features/roles/presentation/pages/groups_page.dart';
import 'package:jobely/features/roles/presentation/pages/role_type_page.dart';
import 'package:jobely/features/roles/presentation/pages/roles_page.dart';
import 'package:jobely/features/security/presentation/pages/company_security_page.dart';
import 'package:jobely/features/security/presentation/pages/devices_page.dart';
import 'package:jobely/features/security/presentation/pages/mfa_page.dart';
import 'package:jobely/features/security/presentation/pages/mfa_setup_page.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/pages/startup_page.dart';
import 'package:jobely/features/session/presentation/require_permission.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/settings/presentation/pages/settings_page.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/pages/card_payment_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_failed_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_method_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_processing_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/plan_selection_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/subscription_activated_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/trial_activated_page.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/support/presentation/pages/contact_page.dart';
import 'package:jobely/features/team/presentation/pages/departure_page.dart';
import 'package:jobely/features/team/presentation/pages/employee_page.dart';
import 'package:jobely/features/team/presentation/pages/members_page.dart';
import 'package:jobely/features/team/presentation/pages/schedule_page.dart';
import 'package:jobely/features/team/presentation/pages/team_page.dart';
import 'package:jobely/features/team_invitations/presentation/pages/invite_team_page.dart';

/// Redirection du parcours de réinitialisation : on ne peut pas atteindre une
/// étape sans avoir validé la précédente.
String? passwordResetGuard(String location, PasswordResetState flow) {
  if (location == AppRoutes.verifyCodePath && flow.email == null) {
    return AppRoutes.forgotPasswordPath;
  }
  if (location == AppRoutes.resetPasswordPath && flow.resetToken == null) {
    return AppRoutes.forgotPasswordPath;
  }
  return null;
}

/// Jeton du lien d'invitation. Il est dans le fragment (`#token=…`), que les
/// navigateurs n'envoient jamais aux serveurs.
String invitationToken(Uri uri) =>
    Uri.splitQueryString(uri.fragment)['token'] ??
    uri.queryParameters['token'] ??
    '';

/// Garde du parcours d'abonnement : chaque étape exige que la précédente ait
/// produit son résultat (formule choisie, essai activé, reçu confirmé).
String? checkoutGuard(
  String location, {
  required PlanSelection selection,
  required TrialInfo? trial,
  required PaymentReceipt? receipt,
}) {
  switch (location) {
    case AppRoutes.paymentMethodPath:
    case AppRoutes.cardPaymentPath:
      return selection.isEmpty ? AppRoutes.plansPath : null;
    case AppRoutes.trialActivatedPath:
      return trial == null ? AppRoutes.plansPath : null;
    case AppRoutes.subscriptionActivatedPath:
      return receipt == null ? AppRoutes.plansPath : null;
  }
  return null;
}

const List<String> _protectedPrefixes = <String>[
  AppRoutes.homePath,
  AppRoutes.notificationsPath,
  AppRoutes.hoursPath,
  AppRoutes.leavePath,
  AppRoutes.payrollPath,
  AppRoutes.profilePath,
  AppRoutes.teamPath,
  AppRoutes.assistantPath,
  '/admin',
  AppRoutes.restrictedPath,
  AppRoutes.changePasswordPath,
  AppRoutes.verifyEmailPath,
  AppRoutes.changeEmailPath,
];

bool _isProtected(String location) {
  if (location == AppRoutes.inviteTeamPath) return false;
  return _protectedPrefixes.any(
    (String p) => location == p || location.startsWith('$p/'),
  );
}

/// Les étapes de la connexion n'ont de sens qu'après le mot de passe.
String? signInGuard(String location, SignInRequest? request) =>
    switch (location) {
      AppRoutes.loginCodePath when request == null => AppRoutes.loginPath,
      AppRoutes.loginCompanyPath
          when request == null || request.companies.isEmpty =>
        AppRoutes.loginPath,
      _ => null,
    };

bool _isLegal(String location) =>
    location == AppRoutes.privacyPath || location == AppRoutes.termsPath;

/// Garde de session : l'espace connecté exige une session ; un mot de passe
/// provisoire se change avant toute autre chose, puis la double authentification
/// s'active si l'entreprise l'exige et que le délai est passé ; en cas de défaut de paiement,
/// l'administrateur est dirigé vers l'écran de régularisation.
String? sessionGuard(String location, AppSession? session) {
  if (session != null && session.passwordChangeRequired) {
    return location == AppRoutes.changePasswordPath || _isLegal(location)
        ? null
        : AppRoutes.changePasswordPath;
  }
  if (session != null && session.mfa.setupRequired) {
    return location == AppRoutes.mfaPath ||
            location == AppRoutes.mfaSetupPath ||
            location == AppRoutes.deleteAccountPath ||
            location == AppRoutes.contactSalesPath ||
            _isLegal(location)
        ? null
        : AppRoutes.mfaPath;
  }
  if (!_isProtected(location)) return null;
  if (session == null) return AppRoutes.loginPath;
  if (session.billingRestricted &&
      session.can(AppPermissions.subscriptionsManage) &&
      location != AppRoutes.restrictedPath &&
      location != AppRoutes.deleteAccountPath &&
      location != AppRoutes.changePasswordPath) {
    return AppRoutes.restrictedPath;
  }
  return null;
}

/// Mois d'une adresse (« 2026-11 ») ; `null` s'il est mal écrit.
DateTime? _monthOf(GoRouterState s) {
  final RegExpMatch? m = RegExp(r'^(20\d{2})-(0[1-9]|1[0-2])$').firstMatch(
    s.pathParameters['month'] ?? s.uri.queryParameters['month'] ?? '',
  );
  return m == null
      ? null
      : DateTime(int.parse(m.group(1)!), int.parse(m.group(2)!));
}

class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Toutes les routes de l'application (écrans 1 à 46 de la maquette).
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final _RouterRefresh refresh = _RouterRefresh();
  // Seulement ce dont dépend `sessionGuard` : une relecture du routeur rouvre la
  // page que l'on est en train de fermer.
  ref.listen(
    sessionProvider.select(
      (AppSession? s) => (
        s?.key,
        s?.passwordChangeRequired,
        s?.mfa.setupRequired,
        s?.billingRestricted,
        s?.can(AppPermissions.subscriptionsManage),
      ),
    ),
    (_, _) => refresh.refresh(),
  );
  ref.onDispose(refresh.dispose);

  Widget guarded(
    List<String> permissions,
    Widget child, {
    bool scaffold = false,
  }) => RequirePermission(
    permissions: permissions,
    scaffold: scaffold,
    child: child,
  );

  return GoRouter(
    initialLocation: DevConfig.isActive
        ? AppRoutes.devGalleryPath
        : AppRoutes.startupPath,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final String location = state.matchedLocation;
      return passwordResetGuard(
            location,
            ref.read(passwordResetFlowProvider),
          ) ??
          checkoutGuard(
            location,
            selection: ref.read(planSelectionProvider),
            trial: ref.read(trialControllerProvider).value,
            receipt: ref.read(paymentControllerProvider).value,
          ) ??
          signInGuard(location, ref.read(signInFlowProvider)) ??
          sessionGuard(location, ref.read(sessionProvider));
    },
    routes: <RouteBase>[
      if (DevConfig.isActive)
        GoRoute(
          path: AppRoutes.devGalleryPath,
          name: AppRoutes.devGalleryName,
          builder: (BuildContext c, GoRouterState s) => const DevGalleryPage(),
        ),
      // ---- Accès
      GoRoute(
        path: AppRoutes.startupPath,
        name: AppRoutes.startupName,
        builder: (BuildContext c, GoRouterState s) => const StartupPage(),
      ),
      GoRoute(
        path: AppRoutes.welcomePath,
        name: AppRoutes.welcomeName,
        builder: (BuildContext c, GoRouterState s) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.loginPath,
        name: AppRoutes.loginName,
        builder: (BuildContext c, GoRouterState s) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.loginCodePath,
        name: AppRoutes.loginCodeName,
        builder: (BuildContext c, GoRouterState s) => const SecondFactorPage(),
      ),
      GoRoute(
        path: AppRoutes.loginCompanyPath,
        name: AppRoutes.loginCompanyName,
        builder: (BuildContext c, GoRouterState s) => const CompanyChoicePage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPasswordPath,
        name: AppRoutes.forgotPasswordName,
        builder: (BuildContext c, GoRouterState s) =>
            const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyCodePath,
        name: AppRoutes.verifyCodeName,
        builder: (BuildContext c, GoRouterState s) => const VerifyCodePage(),
      ),
      GoRoute(
        path: AppRoutes.resetPasswordPath,
        name: AppRoutes.resetPasswordName,
        builder: (BuildContext c, GoRouterState s) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.passwordUpdatedPath,
        name: AppRoutes.passwordUpdatedName,
        builder: (BuildContext c, GoRouterState s) =>
            const PasswordUpdatedPage(),
      ),
      GoRoute(
        path: AppRoutes.activatePath,
        name: AppRoutes.activateName,
        builder: (BuildContext c, GoRouterState s) =>
            ActivateAccountPage(token: invitationToken(s.uri)),
      ),
      GoRoute(
        path: AppRoutes.changePasswordPath,
        name: AppRoutes.changePasswordName,
        builder: (BuildContext c, GoRouterState s) =>
            const ChangePasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmailPath,
        name: AppRoutes.verifyEmailName,
        builder: (BuildContext c, GoRouterState s) => const VerifyEmailPage(),
      ),
      GoRoute(
        path: AppRoutes.changeEmailPath,
        name: AppRoutes.changeEmailName,
        builder: (BuildContext c, GoRouterState s) => const ChangeEmailPage(),
      ),
      GoRoute(
        path: AppRoutes.mfaPath,
        name: AppRoutes.mfaName,
        builder: (BuildContext c, GoRouterState s) => const MfaPage(),
      ),
      GoRoute(
        path: AppRoutes.mfaSetupPath,
        name: AppRoutes.mfaSetupName,
        builder: (BuildContext c, GoRouterState s) => const MfaSetupPage(),
      ),
      GoRoute(
        path: AppRoutes.devicesPath,
        name: AppRoutes.devicesName,
        builder: (BuildContext c, GoRouterState s) => const DevicesPage(),
      ),
      GoRoute(
        path: AppRoutes.privacyPath,
        name: AppRoutes.privacyName,
        builder: (BuildContext c, GoRouterState s) =>
            const LegalTextPage(document: LegalDocument.privacy),
      ),
      GoRoute(
        path: AppRoutes.termsPath,
        name: AppRoutes.termsName,
        builder: (BuildContext c, GoRouterState s) =>
            const LegalTextPage(document: LegalDocument.terms),
      ),
      GoRoute(
        path: AppRoutes.deleteAccountPath,
        name: AppRoutes.deleteAccountName,
        builder: (BuildContext c, GoRouterState s) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.contactSalesPath,
        name: AppRoutes.contactSalesName,
        builder: (BuildContext c, GoRouterState s) => const ContactPage(),
      ),
      // ---- Création d'entreprise, abonnement, invitations
      GoRoute(
        path: AppRoutes.createCompanyPath,
        name: AppRoutes.createCompanyName,
        builder: (BuildContext c, GoRouterState s) => const CreateCompanyPage(),
      ),
      GoRoute(
        path: AppRoutes.plansPath,
        name: AppRoutes.plansName,
        builder: (BuildContext c, GoRouterState s) => const PlanSelectionPage(),
      ),
      GoRoute(
        path: AppRoutes.trialActivatedPath,
        name: AppRoutes.trialActivatedName,
        builder: (BuildContext c, GoRouterState s) =>
            const TrialActivatedPage(),
      ),
      GoRoute(
        path: AppRoutes.paymentMethodPath,
        name: AppRoutes.paymentMethodName,
        builder: (BuildContext c, GoRouterState s) => const PaymentMethodPage(),
      ),
      GoRoute(
        path: AppRoutes.cardPaymentPath,
        name: AppRoutes.cardPaymentName,
        builder: (BuildContext c, GoRouterState s) => const CardPaymentPage(),
      ),
      GoRoute(
        path: AppRoutes.paymentProcessingPath,
        name: AppRoutes.paymentProcessingName,
        builder: (BuildContext c, GoRouterState s) =>
            const PaymentProcessingPage(),
      ),
      GoRoute(
        path: AppRoutes.subscriptionActivatedPath,
        name: AppRoutes.subscriptionActivatedName,
        builder: (BuildContext c, GoRouterState s) =>
            const SubscriptionActivatedPage(),
      ),
      GoRoute(
        path: AppRoutes.paymentFailedPath,
        name: AppRoutes.paymentFailedName,
        builder: (BuildContext c, GoRouterState s) => const PaymentFailedPage(),
      ),
      GoRoute(
        path: AppRoutes.inviteTeamPath,
        name: AppRoutes.inviteTeamName,
        builder: (BuildContext c, GoRouterState s) => const InviteTeamPage(),
      ),
      // ---- Espace connecté : onglets (coque de navigation)
      ShellRoute(
        builder: (BuildContext c, GoRouterState s, Widget child) =>
            AppNavShell(location: s.matchedLocation, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.homePath,
            name: AppRoutes.homeName,
            builder: (BuildContext c, GoRouterState s) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.notificationsPath,
            name: AppRoutes.notificationsName,
            builder: (BuildContext c, GoRouterState s) => NotificationsPage(
              key: ValueKey<String>('${s.uri}'),
              open: s.uri.queryParameters['open'],
            ),
          ),
          GoRoute(
            path: AppRoutes.hoursPath,
            name: AppRoutes.hoursName,
            builder: (BuildContext c, GoRouterState s) =>
                const HoursHistoryPage(),
          ),
          GoRoute(
            path: AppRoutes.leavePath,
            name: AppRoutes.leaveName,
            builder: (BuildContext c, GoRouterState s) => const MyLeavePage(),
          ),
          GoRoute(
            path: AppRoutes.payrollPath,
            name: AppRoutes.payrollName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.payrollView],
              const PayrollPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.compensationsPath,
            name: AppRoutes.compensationsName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.payrollEstimateView],
              const CompensationsPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.payMonthPath,
            name: AppRoutes.payMonthName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.payrollEstimateView],
              PayMonthPage(
                key: ValueKey<String>('${s.uri}'),
                month: _monthOf(s),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.profilePath,
            name: AppRoutes.profileName,
            builder: (BuildContext c, GoRouterState s) => const ProfilePage(),
          ),
          GoRoute(
            path: AppRoutes.teamPath,
            name: AppRoutes.teamName,
            builder: (BuildContext c, GoRouterState s) =>
                guarded(const <String>[
                  AppPermissions.attendanceReview,
                  AppPermissions.employeesView,
                ], const TeamPage()),
          ),
          GoRoute(
            path: AppRoutes.teamLeavePath,
            name: AppRoutes.teamLeaveName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.leaveReview],
              const TeamLeavePage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.assistantPath,
            name: AppRoutes.assistantName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.aiUse],
              const AssistantPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.rolesPath,
            name: AppRoutes.rolesName,
            builder: (BuildContext c, GoRouterState s) => guarded(
              const <String>[AppPermissions.rolesAssign],
              const RolesPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settingsPath,
            name: AppRoutes.settingsName,
            builder: (BuildContext c, GoRouterState s) => const SettingsPage(),
          ),
        ],
      ),
      // ---- Espace connecté : écrans plein écran
      GoRoute(
        path: AppRoutes.declareHoursPath,
        name: AppRoutes.declareHoursName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.attendanceSubmit],
          DeclareHoursPage(
            day: DateTime.tryParse(s.uri.queryParameters['date'] ?? ''),
          ),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.hoursEntryPath,
        name: AppRoutes.hoursEntryName,
        builder: (BuildContext c, GoRouterState s) =>
            HoursEntryPage(entryId: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.correctHoursPath,
        name: AppRoutes.correctHoursName,
        builder: (BuildContext c, GoRouterState s) =>
            CorrectHoursPage(entryId: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.workCategoriesPath,
        name: AppRoutes.workCategoriesName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.projectsManage],
          const WorkCategoriesPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.workCategoryPath,
        name: AppRoutes.workCategoryName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.projectsManage],
          WorkCategoryPage(categoryId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.requestLeavePath,
        name: AppRoutes.requestLeaveName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveRequest],
          const RequestLeavePage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.leaveRequestPath,
        name: AppRoutes.leaveRequestName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveView],
          LeaveRequestPage(requestId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.requestLeaveForPath,
        name: AppRoutes.requestLeaveForName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveReview],
          RequestLeaveForPage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.notificationSettingsPath,
        name: AppRoutes.notificationSettingsName,
        builder: (BuildContext c, GoRouterState s) =>
            const NotificationSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.remindersPath,
        name: AppRoutes.remindersName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[
            AppPermissions.companySettingsManage,
            AppPermissions.attendanceClosePeriod,
          ],
          const RemindersPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.leaveSettingsPath,
        name: AppRoutes.leaveSettingsName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveManageTypes],
          const LeaveSettingsPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.yearEndPath,
        name: AppRoutes.yearEndName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveAdjustBalance],
          const YearEndPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.leaveTypePath,
        name: AppRoutes.leaveTypeName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveManageTypes],
          LeaveTypePage(typeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.holidaysPath,
        name: AppRoutes.holidaysName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.leaveManageTypes],
          const HolidaysPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.memberLeavePath,
        name: AppRoutes.memberLeaveName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[
            AppPermissions.leaveReview,
            AppPermissions.leaveAdjustBalance,
          ],
          MemberLeavePage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.ownPayPath,
        name: AppRoutes.ownPayName,
        redirect: (BuildContext c, GoRouterState s) =>
            _monthOf(s) == null ? AppRoutes.payrollPath : null,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollView],
          OwnPayPage(month: _monthOf(s)!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.payrollSettingsPath,
        name: AppRoutes.payrollSettingsName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollEstimateView],
          const PayrollSettingsPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.paySheetPath,
        name: AppRoutes.paySheetName,
        redirect: (BuildContext c, GoRouterState s) =>
            _monthOf(s) == null ? AppRoutes.payMonthPath : null,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollEstimateView],
          PaySheetPage(
            month: _monthOf(s)!,
            employeeId: s.pathParameters['id']!,
          ),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.employeePath,
        name: AppRoutes.employeeName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[
            AppPermissions.attendanceReview,
            AppPermissions.employeesView,
          ],
          EmployeePage(employeeId: s.pathParameters['id'] ?? ''),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.membersPath,
        name: AppRoutes.membersName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.employeesView],
          const MembersPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.formerMembersPath,
        name: AppRoutes.formerMembersName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.employeesArchive],
          const FormerMembersPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.departurePath,
        name: AppRoutes.departureName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.employeesArchive],
          DeparturePage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.monthClosingPath,
        name: AppRoutes.monthClosingName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.attendanceClosePeriod],
          const MonthClosingPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.memberMonthPath,
        name: AppRoutes.memberMonthName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.attendanceClosePeriod],
          MemberMonthPage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.memberHoursPath,
        name: AppRoutes.memberHoursName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.attendanceView],
          MemberHoursPage(employeeId: s.pathParameters['id'] ?? ''),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.declareForPath,
        name: AppRoutes.declareForName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.attendanceReview],
          DeclareForPage(employeeId: s.pathParameters['id'] ?? ''),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.employeeRolesPath,
        name: AppRoutes.employeeRolesName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.rolesAssign],
          EmployeeRolesPage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.contributionsPath,
        name: AppRoutes.contributionsName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollEstimateView],
          const ContributionsPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.newContributionPath,
        name: AppRoutes.newContributionName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollValidate],
          const ContributionFormPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.changeContributionPath,
        name: AppRoutes.changeContributionName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollValidate],
          ContributionFormPage(contributionId: s.pathParameters['id']),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.memberCompensationPath,
        name: AppRoutes.memberCompensationName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.payrollEstimateView],
          MemberCompensationPage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.newCompensationPath,
        name: AppRoutes.newCompensationName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.compensationConfigure],
          CompensationFormPage(employeeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.changeCompensationPath,
        name: AppRoutes.changeCompensationName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.compensationConfigure],
          CompensationFormPage(
            employeeId: s.pathParameters['id']!,
            compensationId: s.pathParameters['item'],
          ),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.groupsPath,
        name: AppRoutes.groupsName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.organizationManage],
          const GroupsPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.groupPath,
        name: AppRoutes.groupName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.organizationManage],
          GroupPage(groupId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.roleTypePath,
        name: AppRoutes.roleTypeName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.rolesManage],
          RoleTypePage(typeId: s.pathParameters['id']!),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.teamSchedulePath,
        name: AppRoutes.teamScheduleName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[
            AppPermissions.schedulesManage,
            AppPermissions.attendanceReview,
          ],
          const SchedulePage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.subscriptionAdminPath,
        name: AppRoutes.subscriptionAdminName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.subscriptionsManage],
          const SubscriptionAdminPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.auditPath,
        name: AppRoutes.auditName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.auditView],
          const AuditPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.companySecurityPath,
        name: AppRoutes.companySecurityName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.rolesManage],
          const CompanySecurityPage(),
          scaffold: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.restrictedPath,
        name: AppRoutes.restrictedName,
        builder: (BuildContext c, GoRouterState s) =>
            const BillingRestrictedPage(),
      ),
      GoRoute(
        path: AppRoutes.ownDataRequestsPath,
        name: AppRoutes.ownDataRequestsName,
        builder: (BuildContext c, GoRouterState s) => const OwnDataPage(),
      ),
      GoRoute(
        path: AppRoutes.newDataRequestPath,
        name: AppRoutes.newDataRequestName,
        builder: (BuildContext c, GoRouterState s) => NewDataRequestPage(
          field: FileField.fromCode(s.pathParameters['field']),
        ),
      ),
      GoRoute(
        path: AppRoutes.dataRequestsPath,
        name: AppRoutes.dataRequestsName,
        builder: (BuildContext c, GoRouterState s) => guarded(
          const <String>[AppPermissions.dataRequestsManage],
          const DataRequestsPage(),
          scaffold: true,
        ),
      ),
    ],
  );
});
