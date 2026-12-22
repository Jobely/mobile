import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_metric_card.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_status_badge.dart';

/// Écran 26 · Mes congés.
class MyLeavePage extends ConsumerWidget {
  const MyLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<LeaveOverview> overview = ref.watch(leaveOverviewProvider);

    return AppAsyncView<LeaveOverview>(
      value: overview,
      onRetry: () => ref.invalidate(leaveOverviewProvider),
      builder: (BuildContext _, LeaveOverview data) => AppTabPage(
        title: l10n.leaveTitle,
        onRefresh: () => ref.refresh(leaveOverviewProvider.future),
        children: <Widget>[
          AppMetricCard(
            label: l10n.homeLeaveBalance,
            value: l10n.daysCount(data.balanceDays),
            actionLabel: l10n.homeLeaveRequestAction,
            onAction: () => context.push(AppRoutes.requestLeavePath),
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.leaveMyRequests),
          if (data.requests.isEmpty)
            Text(
              l10n.leaveNoRequests,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            AppListCard(
              children: <Widget>[
                for (final LeaveRequest r in data.requests)
                  AppListRow(
                    title:
                        '${r.typeLabel} · ${context.formatDateRange(r.start, r.end)}',
                    subtitle: l10n.daysCount(r.days),
                    trailing: LeaveStatusBadge(status: r.status),
                  ),
              ],
            ),
          if (data.teamAbsences.isNotEmpty) ...<Widget>[
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.leaveTeamAbsences),
            AppListCard(
              children: <Widget>[
                for (final TeamAbsence a in data.teamAbsences)
                  AppListRow(
                    title: a.name,
                    subtitle: context.formatDateRange(a.start, a.end),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
