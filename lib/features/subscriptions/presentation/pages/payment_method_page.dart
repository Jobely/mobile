import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_error_state.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_selectable_card.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/billing_labels.dart';
import 'package:flutter/material.dart';

/// Écran 11 · Moyen de paiement.
class PaymentMethodPage extends ConsumerWidget {
  const PaymentMethodPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<CheckoutQuote> quote = ref.watch(checkoutQuoteProvider);

    return quote.when(
      loading: () => const Scaffold(body: AppLoader()),
      error: (Object error, StackTrace _) => Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () => context.popOrGo(AppRoutes.plansPath),
          ),
        ),
        body: AppErrorState(
          message: errorMessage(error, l10n),
          onRetry: () => ref.invalidate(checkoutQuoteProvider),
        ),
      ),
      data: (CheckoutQuote data) {
        final PaymentMethodType? chosen = ref.watch(
          paymentMethodSelectionProvider,
        );
        final PaymentMethodType? method =
            chosen != null && data.availableMethods.contains(chosen)
            ? chosen
            : data.availableMethods.firstOrNull;

        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.plansPath),
          title: l10n.paymentMethodTitle,
          bottom: AppButton(
            label: l10n.commonContinue,
            onPressed: method == null
                ? null
                : () => _continue(context, ref, data, method),
          ),
          children: <Widget>[
            AppCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.paymentSummaryPlan(
                            data.planName,
                            data.cycle.label(l10n),
                          ),
                          style: context.textStyles.titleMedium,
                        ),
                        Text(
                          l10n.paymentRenewsOn(
                            context.formatDate(data.renewalDate),
                          ),
                          style: context.textStyles.labelLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapMd,
                  Text(
                    context.formatMoney(data.amount),
                    style: context.textStyles.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            for (final PaymentMethodType m in data.availableMethods)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppSelectableCard(
                  showRadio: true,
                  selected: m == method,
                  onTap: () => ref
                      .read(paymentMethodSelectionProvider.notifier)
                      .select(m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        m.title(l10n),
                        style: context.textStyles.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        m.hint(l10n),
                        style: context.textStyles.labelLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _continue(
    BuildContext context,
    WidgetRef ref,
    CheckoutQuote quote,
    PaymentMethodType method,
  ) {
    ref.read(paymentMethodSelectionProvider.notifier).select(method);
    if (method == PaymentMethodType.card) {
      context.push(AppRoutes.cardPaymentPath);
      return;
    }
    // Les autres moyens sont finalisés par le prestataire côté serveur.
    ref
        .read(paymentControllerProvider.notifier)
        .pay(PaymentRequest(quoteId: quote.id, method: method));
    context.go(AppRoutes.paymentProcessingPath);
  }
}
