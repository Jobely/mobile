import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_metric_card.dart';
import 'package:jobely/core/widgets/app_progress_bar.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/email_unverified_banner.dart';
import 'package:jobely/features/billing_admin/presentation/widgets/renewal_notice.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/presentation/providers/home_providers.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:jobely/features/security/presentation/widgets/mfa_deadline_banner.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Écran 20 · Accueil (toutes les données viennent du serveur).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  void _openTodo(BuildContext context, HomeTodo todo) {
    switch (todo.kind) {
      case HomeTodoKind.hoursDispute:
        if (todo.targetId != null) {
          context.push(AppRoutes.hoursEntryLocation(todo.targetId!));
        }
      case HomeTodoKind.payslip:
        context.go(AppRoutes.payrollPath);
      case HomeTodoKind.leaveRequest:
        context.go(AppRoutes.teamLeavePath);
      case HomeTodoKind.other:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSession? session = ref.watch(sessionProvider);
    final AsyncValue<HomeOverview> overview = ref.watch(homeOverviewProvider);

    final Object? error = overview.error;
    if (error is AppFailure && error.type == AppFailureType.notConfigured) {
      return _StarterHome(session: session);
    }

    return AppAsyncView<HomeOverview>(
      value: overview,
      onRetry: () => ref.invalidate(homeOverviewProvider),
      builder: (BuildContext _, HomeOverview data) => AppTabPage(
        subtitle: context.formatWeekdayDayMonth(DateTime.now()),
        title: l10n.homeGreeting(session?.firstName ?? ''),
        onRefresh: () => ref.refresh(homeOverviewProvider.future),
        actions: const <Widget>[NotificationBell()],
        children: <Widget>[
          const EmailUnverifiedBanner(),
          const MfaDeadlineBanner(),
          const PermissionGate(
            permission: AppPermissions.subscriptionsManage,
            child: RenewalNotice(),
          ),
          if (data.todos.isNotEmpty) ...<Widget>[
            AppSectionHeader(
              title: l10n.homeTodoTitle,
              actionLabel: l10n.commonSeeAll,
              onAction: () => context.push(AppRoutes.notificationsPath),
            ),
            AppListCard(
              children: <Widget>[
                for (final HomeTodo todo in data.todos)
                  AppListRow(
                    title: todo.title,
                    subtitle: todo.subtitle,
                    showChevron: true,
                    onTap: () => _openTodo(context, todo),
                  ),
              ],
            ),
            AppSpacing.gapXl,
          ],
          AppMetricCard(
            label: l10n.homeToday,
            value: context.formatDuration(data.todayMinutes),
          ),
          AppSpacing.gapMd,
          AppMetricCard(
            label: l10n.homeThisWeek,
            value: context.formatDuration(data.weekMinutes),
            caption: l10n.homeWeekOf(
              context.formatDuration(data.weekExpectedMinutes),
            ),
          ),
          if (data.weekExpectedMinutes > 0) ...<Widget>[
            AppSpacing.gapSm,
            AppProgressBar(
              value: data.weekMinutes / data.weekExpectedMinutes,
              semanticLabel: l10n.homeThisWeek,
            ),
          ],
          if (data.leaveBalanceDays != null) ...<Widget>[
            AppSpacing.gapMd,
            AppMetricCard(
              label: l10n.homeLeaveBalance,
              value: l10n.daysCount(data.leaveBalanceDays!),
              actionLabel: l10n.homeLeaveRequestAction,
              onAction: () => context.push(AppRoutes.requestLeavePath),
            ),
          ],
          AppSpacing.gapXl,
          PermissionGate(
            permission: AppPermissions.attendanceSubmit,
            child: AppButton(
              label: l10n.homeDeclareHours,
              icon: Icons.add_rounded,
              onPressed: () => context.push(AppRoutes.declareHoursPath),
            ),
          ),
          PermissionGate(
            permission: AppPermissions.reportsView,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.assistantTitle,
                icon: Icons.auto_awesome_outlined,
                onPressed: () => context.push(AppRoutes.assistantPath),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Accueil tant que le serveur ne fournit pas de vue d'ensemble : aucune donnée
/// inventée, seulement les actions réellement disponibles.
class _StarterHome extends StatelessWidget {
  const _StarterHome({required this.session});

  final AppSession? session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool canInvite =
        session?.can(AppPermissions.employeesCreate) ?? false;
    final bool canBilling =
        session?.can(AppPermissions.subscriptionsManage) ?? false;
    final bool canDeclare =
        !(session?.billingRestricted ?? false) &&
        (session?.can(AppPermissions.attendanceSubmit) ?? false);
    final bool canLeave =
        !(session?.billingRestricted ?? false) &&
        (session?.can(AppPermissions.leaveRequest) ?? false);
    final bool canPay =
        !(session?.billingRestricted ?? false) &&
        (session?.can(AppPermissions.payrollView) ?? false);
    final String firstName = session?.firstName ?? '';
    return AppTabPage(
      subtitle: session?.teamName,
      title: l10n.homeGreeting(
        firstName.isEmpty ? session?.displayName ?? '' : firstName,
      ),
      actions: <Widget>[
        if (!(session?.billingRestricted ?? false)) const NotificationBell(),
      ],
      children: <Widget>[
        const EmailUnverifiedBanner(),
        const MfaDeadlineBanner(),
        if (canBilling) const RenewalNotice(),
        if (session?.billingRestricted ?? false)
          AppBanner(
            tone: AppTone.warning,
            message: l10n.failureSubscriptionInactive,
          ),
        if (!(session?.billingRestricted ?? false)) const _Todo(),
        if (canDeclare ||
            canLeave ||
            canPay ||
            canInvite ||
            canBilling) ...<Widget>[
          AppSpacing.gapXl,
          AppListCard(
            children: <Widget>[
              if (canDeclare) ...<Widget>[
                AppListRow(
                  title: l10n.homeDeclareHours,
                  leading: const AppIconBadge(icon: Icons.more_time_rounded),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.declareHoursPath),
                ),
                AppListRow(
                  title: l10n.hoursTitle,
                  leading: const AppIconBadge(icon: Icons.schedule_outlined),
                  showChevron: true,
                  onTap: () => context.go(AppRoutes.hoursPath),
                ),
              ],
              if (canLeave)
                AppListRow(
                  title: l10n.leaveTitle,
                  leading: const AppIconBadge(
                    icon: Icons.beach_access_outlined,
                  ),
                  showChevron: true,
                  onTap: () => context.go(AppRoutes.leavePath),
                ),
              if (canPay)
                AppListRow(
                  title: l10n.payTitle,
                  leading: const AppIconBadge(icon: Icons.payments_outlined),
                  showChevron: true,
                  onTap: () => context.go(AppRoutes.payrollPath),
                ),
              if (canInvite)
                AppListRow(
                  title: l10n.inviteTitle,
                  leading: const AppIconBadge(
                    icon: Icons.person_add_alt_1_outlined,
                  ),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.inviteTeamPath),
                ),
              if (canBilling)
                AppListRow(
                  title: l10n.subAdminTitle,
                  leading: const AppIconBadge(icon: Icons.credit_card_outlined),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.subscriptionAdminPath),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Heures renvoyées à corriger, heures d'équipe à contrôler, congés à décider.
class _Todo extends ConsumerWidget {
  const _Todo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // En cas d'échec, l'accueil reste utilisable : les écrans dédiés diront pourquoi.
    final HoursTodo? hours = ref.can(AppPermissions.attendanceView)
        ? ref.watch(hoursTodoProvider).value
        : null;
    final int leaves = ref.can(AppPermissions.leaveReview)
        ? ref.watch(leaveTodoProvider).value ?? 0
        : 0;
    final List<Widget> rows = <Widget>[
      if (hours != null) ...<Widget>[
        for (final ({DateTime date, String id}) e in hours.toAnswer)
          AppListRow(
            title: l10n.homeHoursToAnswer,
            subtitle: context.formatWeekdayDayMonth(e.date),
            leading: const AppIconBadge(icon: Icons.reply_rounded),
            showChevron: true,
            onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
          ),
        if (hours.toReview > 0)
          AppListRow(
            title: l10n.teamPendingCount(hours.toReview),
            leading: const AppIconBadge(icon: Icons.fact_check_outlined),
            showChevron: true,
            onTap: () => context.go(AppRoutes.teamPath),
          ),
      ],
      if (leaves > 0)
        AppListRow(
          title: l10n.homeLeaveToDecide(leaves),
          leading: const AppIconBadge(icon: Icons.beach_access_outlined),
          showChevron: true,
          onTap: () => context.go(AppRoutes.teamLeavePath),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSectionHeader(title: l10n.homeTodoTitle),
          AppListCard(children: rows),
        ],
      ),
    );
  }
}
