import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/billing_labels.dart';
import 'package:flutter/material.dart';

/// Écran 14 · Abonnement activé (reçu confirmé par le serveur).
class SubscriptionActivatedPage extends ConsumerWidget {
  const SubscriptionActivatedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final PaymentReceipt? receipt = ref.watch(paymentControllerProvider).value;
    if (receipt == null) return const Scaffold();

    return AppFormPage(
      centerContent: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            label: l10n.subscriptionInviteTeam,
            onPressed: () => context.go(AppRoutes.inviteTeamPath),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonLater,
            onPressed: () => context.go(AppRoutes.homePath),
          ),
        ],
      ),
      children: <Widget>[
        AppStatusView(
          icon: Icons.check_rounded,
          tone: AppTone.success,
          title: l10n.subscriptionActivatedTitle,
          message: l10n.subscriptionActivatedMessage,
          extra: SizedBox(
            width: double.infinity,
            child: AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(
                  label: l10n.summaryPlan,
                  value: l10n.paymentSummaryPlan(
                    receipt.planName,
                    receipt.cycle.label(l10n),
                  ),
                ),
                AppSummaryEntry(
                  label: l10n.summaryAmount,
                  value: context.formatMoney(receipt.amount),
                ),
                AppSummaryEntry(
                  label: l10n.summaryNextRenewal,
                  value: context.formatDate(receipt.nextRenewalDate),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
