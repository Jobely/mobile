import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_progress_bar.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/billing_labels.dart';

/// Écran 38 · Abonnement et facturation de l'entreprise.
class SubscriptionAdminPage extends ConsumerWidget {
  const SubscriptionAdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<SubscriptionOverview> overview = ref.watch(
      subscriptionOverviewProvider,
    );
    final bool busy = ref.watch(billingActionsControllerProvider).isLoading;

    return AppAsyncView<SubscriptionOverview>(
      value: overview,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(subscriptionOverviewProvider),
      builder: (BuildContext _, SubscriptionOverview s) {
        final int? limit = s.seatLimit;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.settingsPath),
          title: l10n.subAdminTitle,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppButton(
                label: l10n.subAdminChangePlan,
                onPressed: () => context.push(AppRoutes.plansPath),
              ),
              AppSpacing.gapSm,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: l10n.subAdminCancel,
                onPressed: busy || !s.isActive
                    ? null
                    : () async {
                        final bool ok = await AppDialog.confirm(
                          context,
                          title: l10n.subAdminCancelTitle,
                          message: l10n.subAdminCancelMessage,
                          confirmLabel: l10n.subAdminCancel,
                          isDestructive: true,
                        );
                        if (!ok) return;
                        final bool done = await ref
                            .read(billingActionsControllerProvider.notifier)
                            .cancel();
                        if (!done && context.mounted) {
                          AppFeedback.showError(
                            context,
                            ref.read(billingActionsControllerProvider).error!,
                          );
                        }
                      },
              ),
            ],
          ),
          children: <Widget>[
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(label: l10n.summaryPlan, value: s.planName),
                AppSummaryEntry(
                  label: l10n.subAdminBilling,
                  value: s.cycle.label(l10n),
                ),
                AppSummaryEntry(
                  label: l10n.subAdminNextBilling,
                  value: context.formatDate(s.nextBillingDate),
                ),
                AppSummaryEntry(
                  label: l10n.subAdminStatus,
                  value: s.isActive
                      ? l10n.subAdminStatusActive
                      : l10n.subAdminStatusCancelled,
                ),
              ],
            ),
            AppSpacing.gapMd,
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(
                  label: l10n.inviteCapacityLabel,
                  value: limit == null
                      ? '${s.seatsUsed}'
                      : l10n.inviteCapacityValue(s.seatsUsed, limit),
                ),
              ],
            ),
            if (limit != null && limit > 0) ...<Widget>[
              AppSpacing.gapSm,
              AppProgressBar(value: s.seatsUsed / limit, height: 8),
            ],
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.subAdminInvoices),
            AppListCard(
              children: <Widget>[
                for (final Invoice i in s.invoices)
                  AppListRow(
                    title: context.formatMonthYear(i.month),
                    subtitle: context.formatMoney(i.amount),
                    trailing: AppBadge(
                      label: i.paid
                          ? l10n.subAdminInvoicePaid
                          : l10n.subAdminInvoiceUnpaid,
                      tone: i.paid ? AppTone.success : AppTone.error,
                    ),
                  ),
              ],
            ),
            AppSpacing.gapLg,
            AppFootnote(l10n.subAdminDataKept),
          ],
        );
      },
    );
  }
}
