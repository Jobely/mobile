import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

/// Écran 27 · Ma paie (estimation personnelle, jamais visible par défaut pour autrui).
class PayrollPage extends ConsumerWidget {
  const PayrollPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<PayrollEstimate> estimate = ref.watch(
      payrollEstimateProvider,
    );

    return AppAsyncView<PayrollEstimate>(
      value: estimate,
      onRetry: () => ref.invalidate(payrollEstimateProvider),
      builder: (BuildContext _, PayrollEstimate data) => AppTabPage(
        title: l10n.payTitle,
        onRefresh: () => ref.refresh(payrollEstimateProvider.future),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      context.formatMonthYear(data.month),
                      style: context.textStyles.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    AppBadge(label: l10n.payInProgress, tone: AppTone.info),
                  ],
                ),
                AppSpacing.gapSm,
                Text(
                  context.formatMoney(data.estimatedAmount),
                  style: context.textStyles.headlineMedium,
                ),
                Text(
                  l10n.payEstimateCaption,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(
                label: l10n.payValidatedHours,
                value: context.formatDuration(data.validatedMinutes),
              ),
              AppSummaryEntry(
                label: l10n.payPendingHours,
                value: context.formatDuration(data.pendingMinutes),
              ),
              AppSummaryEntry(
                label: l10n.payMode,
                value: data.payMode == PayMode.hourly
                    ? l10n.payModeHourly
                    : l10n.payModeMonthly,
              ),
            ],
          ),
          if (data.pendingMinutes > 0) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(message: l10n.payPendingNotice),
          ],
          AppSpacing.gapXl,
          AppSectionHeader(
            title: l10n.payHistory,
            actionLabel: l10n.payPayslips,
            onAction: () => context.push(AppRoutes.payslipsPath),
          ),
          AppListCard(
            children: <Widget>[
              for (final PayrollHistoryItem h in data.history)
                AppListRow(
                  title: context.formatMonthYear(h.month),
                  trailing: AppBadge(
                    label: h.paid ? l10n.payStatusPaid : l10n.payStatusPending,
                    tone: h.paid ? AppTone.success : AppTone.warning,
                  ),
                ),
            ],
          ),
          AppSpacing.gapLg,
          AppFootnote(l10n.payConfidentialNote),
        ],
      ),
    );
  }
}
