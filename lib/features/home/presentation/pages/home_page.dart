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
import 'package:jobely/core/widgets/app_shortcut_grid.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/email_unverified_banner.dart';
import 'package:jobely/features/billing_admin/presentation/widgets/renewal_notice.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/presentation/providers/calendar_providers.dart';
import 'package:jobely/features/home/presentation/providers/home_providers.dart';
import 'package:jobely/features/home/presentation/widgets/work_calendar.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';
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
    final bool canDeclare =
        session?.can(AppPermissions.attendanceSubmit) ?? false;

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
        onRefresh: () async {
          if (canDeclare) await refreshCalendar(ref);
          return ref.refresh(homeOverviewProvider.future);
        },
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
          if (!canDeclare) ...<Widget>[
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
          ],
          PermissionGate(
            permission: AppPermissions.reportsView,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.assistantTitle,
                icon: Icons.auto_awesome_outlined,
                onPressed: () => context.push(AppRoutes.assistantPath),
              ),
            ),
          ),
          // En dernier : la légende est le pied de page.
          if (canDeclare) const WorkCalendar(),
        ],
      ),
    );
  }
}

/// Accueil tant que le serveur ne fournit pas de vue d'ensemble : aucune donnée
/// inventée, seulement les actions réellement disponibles.
class _StarterHome extends ConsumerWidget {
  const _StarterHome({required this.session});

  final AppSession? session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    // Un collaborateur a déjà ses heures, congés et paie en onglets, et le
    // calendrier sert à déclarer.
    final bool shortcuts =
        !(canDeclare && session?.navProfile == NavProfile.employee);
    final String firstName = session?.firstName ?? '';
    return AppTabPage(
      subtitle: session?.teamName,
      title: l10n.homeGreeting(
        firstName.isEmpty ? session?.displayName ?? '' : firstName,
      ),
      actions: <Widget>[
        if (!(session?.billingRestricted ?? false)) const NotificationBell(),
      ],
      onRefresh: canDeclare ? () => refreshCalendar(ref) : null,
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
        if (shortcuts && (canDeclare || canLeave || canPay) ||
            canInvite ||
            canBilling) ...<Widget>[
          AppSpacing.gapXl,
          AppShortcutGrid(
            items: <AppShortcut>[
              if (shortcuts && canDeclare) ...<AppShortcut>[
                AppShortcut(
                  icon: Icons.more_time_rounded,
                  label: l10n.homeDeclareHours,
                  onTap: () => context.push(AppRoutes.declareHoursPath),
                ),
                AppShortcut(
                  icon: Icons.schedule_outlined,
                  label: l10n.hoursTitle,
                  onTap: () => context.go(AppRoutes.hoursPath),
                ),
              ],
              if (shortcuts && canLeave)
                AppShortcut(
                  icon: Icons.beach_access_outlined,
                  label: l10n.leaveTitle,
                  onTap: () => context.go(AppRoutes.leavePath),
                ),
              if (shortcuts && canPay)
                AppShortcut(
                  icon: Icons.payments_outlined,
                  label: l10n.payTitle,
                  onTap: () => context.go(AppRoutes.payrollPath),
                ),
              if (canInvite)
                AppShortcut(
                  icon: Icons.person_add_alt_1_outlined,
                  label: l10n.inviteTitle,
                  onTap: () => context.push(AppRoutes.inviteTeamPath),
                ),
              if (canBilling)
                AppShortcut(
                  icon: Icons.credit_card_outlined,
                  label: l10n.subAdminTitle,
                  onTap: () => context.push(AppRoutes.subscriptionAdminPath),
                ),
            ],
          ),
          if (canDeclare) AppSpacing.gapXl,
        ],
        if (canDeclare) const WorkCalendar(),
      ],
    );
  }
}

/// Heures renvoyées à corriger, heures d'équipe à contrôler, congés et
/// rectifications à décider.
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
    final int corrections = ref.can(AppPermissions.dataRequestsManage)
        ? ref.watch(dataRequestTodoProvider).value ?? 0
        : 0;
    final List<AppShortcut> items = <AppShortcut>[
      if (hours != null) ...<AppShortcut>[
        for (final ({DateTime date, String id}) e in hours.toAnswer)
          AppShortcut(
            icon: Icons.reply_rounded,
            label: l10n.homeHoursToAnswer,
            caption: context.formatWeekdayDayMonth(e.date),
            onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
          ),
        if (hours.toReview > 0)
          AppShortcut(
            icon: Icons.fact_check_outlined,
            label: l10n.teamPendingCount(hours.toReview),
            onTap: () => context.go(AppRoutes.teamPath),
          ),
      ],
      if (leaves > 0)
        AppShortcut(
          icon: Icons.beach_access_outlined,
          label: l10n.homeLeaveToDecide(leaves),
          onTap: () => context.go(AppRoutes.teamLeavePath),
        ),
      if (corrections > 0)
        AppShortcut(
          icon: Icons.edit_note_rounded,
          label: l10n.homeDataRequests(corrections),
          onTap: () => context.push(AppRoutes.dataRequestsPath),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSectionHeader(title: l10n.homeTodoTitle),
          // Un collaborateur n'y voit que ses heures à revoir : une liste.
          if (ref.watch(sessionProvider)?.navProfile == NavProfile.employee)
            AppListCard(
              children: <Widget>[
                for (final AppShortcut i in items)
                  AppListRow(
                    title: i.label,
                    subtitle: i.caption,
                    leading: AppIconBadge(icon: i.icon),
                    showChevron: true,
                    onTap: i.onTap,
                  ),
              ],
            )
          else
            AppShortcutGrid(items: items),
        ],
      ),
    );
  }
}
