import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_metric_card.dart';
import 'package:jobely/core/widgets/app_progress_bar.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/presentation/providers/home_providers.dart';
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
          context.push(AppRoutes.disputeLocation(todo.targetId!));
        }
      case HomeTodoKind.payslip:
        context.go(AppRoutes.payslipsPath);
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

    return AppAsyncView<HomeOverview>(
      value: overview,
      onRetry: () => ref.invalidate(homeOverviewProvider),
      builder: (BuildContext _, HomeOverview data) => AppTabPage(
        subtitle: context.formatWeekdayDayMonth(DateTime.now()),
        title: l10n.homeGreeting(session?.firstName ?? ''),
        onRefresh: () => ref.refresh(homeOverviewProvider.future),
        actions: <Widget>[
          Badge(
            isLabelVisible: data.unreadNotifications > 0,
            label: Text('${data.unreadNotifications}'),
            child: IconButton(
              tooltip: l10n.notificationsTitle,
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => context.push(AppRoutes.notificationsPath),
            ),
          ),
        ],
        children: <Widget>[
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
