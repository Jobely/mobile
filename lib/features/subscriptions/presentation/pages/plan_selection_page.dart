import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_error_state.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_selectable_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/billing_labels.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/start_trial_button.dart';
import 'package:flutter/material.dart';

/// Écrans 8 et 9 · Choix de la formule (mensuel / annuel).
class PlanSelectionPage extends ConsumerWidget {
  const PlanSelectionPage({super.key});

  /// L'entreprise existe déjà : on ne revient pas à sa création. Pendant
  /// l'inscription, on ne quitte pas cette étape sans savoir que l'essai commence.
  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    int? trialDays,
  ) async {
    if (context.canPop()) return context.pop();
    final AppSession? session = ref.read(sessionProvider);
    if (session == null) return context.go(AppRoutes.createCompanyPath);
    if (session.billingRestricted) return context.go(AppRoutes.restrictedPath);
    if (trialDays == null) return context.go(AppRoutes.homePath);

    final l10n = context.l10n;
    final bool later = await AppDialog.confirm(
      context,
      title: l10n.plansLaterTitle,
      message: l10n.plansLaterMessage(trialDays),
      confirmLabel: l10n.plansLaterConfirm,
      cancelLabel: l10n.plansLaterStay,
    );
    if (later && context.mounted) await startTrial(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<PlanCatalog> catalog = ref.watch(planCatalogProvider);

    return catalog.when(
      loading: () => const Scaffold(body: AppLoader()),
      error: (Object error, StackTrace _) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => _leave(context, ref, null)),
        ),
        body: AppErrorState(
          message: errorMessage(error, l10n),
          onRetry: () => ref.invalidate(planCatalogProvider),
        ),
      ),
      data: (PlanCatalog data) {
        if (data.plans.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: AppEmptyState(title: l10n.stateEmptyTitle),
          );
        }
        final PlanSelection selection = ref.watch(planSelectionProvider);
        final SubscriptionPlan selected =
            data.byId(selection.planId) ?? data.recommended!;
        final BillingCycle cycle = data.hasAnnualPrices
            ? selection.cycle
            : BillingCycle.monthly;
        final int? savings = data.annualSavingsPercent;

        final int? trialDays = data.trialDays;
        final String? subtitle = cycle == BillingCycle.monthly
            ? (trialDays == null ? null : l10n.plansSubtitleMonthly(trialDays))
            : (savings == null ? null : l10n.plansSubtitleAnnual(savings));

        return AppFormPage(
          onBack: () => _leave(context, ref, trialDays),
          title: l10n.plansTitle,
          subtitle: subtitle,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppButton(
                label: l10n.commonContinue,
                onPressed: () {
                  ref
                      .read(planSelectionProvider.notifier)
                      .selectPlan(selected.id);
                  context.push(AppRoutes.paymentMethodPath);
                },
              ),
              AppSpacing.gapSm,
              const StartTrialButton(),
            ],
          ),
          children: <Widget>[
            if (data.hasAnnualPrices) ...<Widget>[
              AppSegmentedControl<BillingCycle>(
                selected: cycle,
                onChanged: ref.read(planSelectionProvider.notifier).selectCycle,
                segments: <AppSegment<BillingCycle>>[
                  AppSegment<BillingCycle>(
                    value: BillingCycle.monthly,
                    label: BillingCycle.monthly.label(l10n),
                  ),
                  AppSegment<BillingCycle>(
                    value: BillingCycle.annual,
                    label: BillingCycle.annual.label(l10n),
                  ),
                ],
              ),
              AppSpacing.gapLg,
            ],
            for (final SubscriptionPlan plan in data.plans) ...<Widget>[
              _PlanCard(
                plan: plan,
                cycle: cycle,
                selected: plan.id == selected.id,
                onTap: () => ref
                    .read(planSelectionProvider.notifier)
                    .selectPlan(plan.id),
              ),
              AppSpacing.gapMd,
            ],
            AppSpacing.gapXs,
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    l10n.plansEnterprisePrompt,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  AppLink(
                    label: l10n.plansContactTeam,
                    onPressed: () => context.push(AppRoutes.contactSalesPath),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.cycle,
    required this.selected,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final BillingCycle cycle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int? limit = plan.collaboratorLimit;
    final String details = <String>[
      if (limit != null) l10n.plansCollaboratorLimit(limit),
      if (plan.tagline.isNotEmpty) plan.tagline,
    ].join(' · ');

    return AppSelectableCard(
      selected: selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(plan.name, style: context.textStyles.titleMedium),
              if (plan.isRecommended)
                AppBadge(label: l10n.plansRecommended, tone: AppTone.info),
            ],
          ),
          AppSpacing.gapSm,
          Text.rich(
            TextSpan(
              text: context.formatMoney(plan.priceFor(cycle)),
              style: context.textStyles.titleLarge,
              children: <InlineSpan>[
                TextSpan(
                  text: ' ${cycle.perPeriod(l10n)}',
                  style: context.textStyles.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapXs,
          Text(
            details,
            style: context.textStyles.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
