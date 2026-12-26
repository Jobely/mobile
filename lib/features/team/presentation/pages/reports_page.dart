import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_bar_chart.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_metric_card.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 34 · Rapports du mois.
class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<ReportsOverview> reports = ref.watch(reportsProvider);

    return AppAsyncView<ReportsOverview>(
      value: reports,
      onRetry: () => ref.invalidate(reportsProvider),
      builder: (BuildContext _, ReportsOverview data) => AppTabPage(
        title: l10n.reportsTitle,
        subtitle: context.formatMonthYear(data.monthLabelDate),
        onRefresh: () => ref.refresh(reportsProvider.future),
        children: <Widget>[
          AppMetricCard(
            label: l10n.reportsValidatedHours,
            value: context.formatDuration(data.validatedMinutes),
          ),
          AppSpacing.gapMd,
          AppMetricCard(
            label: l10n.reportsAbsences,
            value: l10n.daysCount(data.absenceDays),
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.reportsWeekly),
          AppCard(
            child: AppBarChart(
              semanticLabel: l10n.reportsWeekly,
              values: <double>[for (final int m in data.weeklyMinutes) m / 60],
              labels: <String>[
                for (int i = 0; i < data.weeklyMinutes.length; i++)
                  l10n.reportsWeekShort(i + 1),
              ],
            ),
          ),
          if (data.anomalies.isNotEmpty) ...<Widget>[
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.reportsAnomalies),
            AppListCard(
              children: <Widget>[
                for (final ReportAnomaly a in data.anomalies)
                  AppListRow(
                    title: a.title,
                    trailing: AppBadge(
                      label: a.needsReview
                          ? l10n.reportsToReview
                          : l10n.reportsChecked,
                      tone: a.needsReview ? AppTone.warning : AppTone.success,
                    ),
                  ),
              ],
            ),
          ],
          PermissionGate(
            permission: AppPermissions.aiUse,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.assistantOpen,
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
