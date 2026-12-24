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
import 'package:jobely/features/billing_admin/presentation/widgets/renewal_notice.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/billing_labels.dart';

/// Écran 38 · Abonnement et facturation de l'entreprise.
class SubscriptionAdminPage extends ConsumerWidget {
  const SubscriptionAdminPage({super.key});

  Future<void> _setCancelled(
    BuildContext context,
    WidgetRef ref,
    bool cancelled,
  ) async {
    final l10n = context.l10n;
    if (cancelled) {
      final bool ok = await AppDialog.confirm(
        context,
        title: l10n.subAdminCancelTitle,
        message: l10n.subAdminCancelMessage,
        confirmLabel: l10n.subAdminCancel,
        isDestructive: true,
      );
      if (!ok) return;
    }
    final bool done = await ref
        .read(billingActionsControllerProvider.notifier)
        .setCancelled(cancelled);
    if (!done && context.mounted) {
      AppFeedback.showError(
        context,
        ref.read(billingActionsControllerProvider).error!,
      );
    }
  }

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
                // Échéance proche : l'action principale est de renouveler.
                variant: s.renewalDue
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                label: l10n.subAdminChangePlan,
                onPressed: () => context.push(AppRoutes.plansPath),
              ),
              AppSpacing.gapSm,
              // Rien à résilier pendant l'essai : il s'arrête tout seul.
              if (s.status == SubscriptionStatus.active)
                AppButton(
                  variant: AppButtonVariant.tertiary,
                  label: s.endsAtNextDate
                      ? l10n.subAdminResume
                      : l10n.subAdminCancel,
                  onPressed: busy
                      ? null
                      : () => _setCancelled(context, ref, !s.endsAtNextDate),
                ),
            ],
          ),
          children: <Widget>[
            const RenewalNotice(),
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(label: l10n.summaryPlan, value: s.planName),
                if (s.cycle case final BillingCycle cycle)
                  AppSummaryEntry(
                    label: l10n.subAdminBilling,
                    value: cycle.label(l10n),
                  ),
                if (s.nextDate case final DateTime date)
                  AppSummaryEntry(
                    label: switch (s.status) {
                      SubscriptionStatus.trial => l10n.subAdminTrialEnd,
                      SubscriptionStatus.active when !s.endsAtNextDate =>
                        l10n.subAdminNextBilling,
                      _ => l10n.subAdminAccessUntil,
                    },
                    value: context.formatDate(date),
                  ),
                if (s.nextPlanName case final String plan)
                  AppSummaryEntry(
                    label: l10n.subAdminNextPlan,
                    value: s.nextPlanDate == null
                        ? plan
                        : l10n.subAdminNextPlanValue(
                            plan,
                            context.formatDate(s.nextPlanDate!),
                          ),
                  ),
                AppSummaryEntry(
                  label: l10n.subAdminStatus,
                  value: switch (s.status) {
                    SubscriptionStatus.trial => l10n.subAdminStatusTrial,
                    SubscriptionStatus.active when s.endsAtNextDate =>
                      l10n.subAdminStatusCancelled,
                    SubscriptionStatus.active => l10n.subAdminStatusActive,
                    SubscriptionStatus.grace => l10n.subAdminStatusGrace,
                    SubscriptionStatus.inactive => l10n.subAdminStatusInactive,
                  },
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
            if (s.invoices.isNotEmpty) ...<Widget>[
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
                        tone: i.paid ? AppTone.success : AppTone.warning,
                      ),
                    ),
                ],
              ),
            ],
            AppSpacing.gapLg,
            AppFootnote(l10n.subAdminDataKept),
          ],
        );
      },
    );
  }
}
