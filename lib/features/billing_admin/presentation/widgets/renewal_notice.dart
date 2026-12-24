import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

/// Échéance proche ou dépassée : la date et le renouvellement en un geste.
/// Vide quand le serveur ne demande rien ; un échec de lecture ne gêne pas
/// l'écran qui l'affiche.
class RenewalNotice extends ConsumerStatefulWidget {
  const RenewalNotice({super.key});

  @override
  ConsumerState<RenewalNotice> createState() => _RenewalNoticeState();
}

class _RenewalNoticeState extends ConsumerState<RenewalNotice> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Retour dans l'application, souvent depuis l'e-mail de rappel : l'état
    // gardé en mémoire peut dater de plusieurs jours.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref
          ..invalidate(subscriptionOverviewProvider)
          ..invalidate(renewalQuoteProvider);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _renew(CheckoutQuote quote) {
    final PaymentMethodType method = quote.availableMethods.first;
    // Conservé pour « Réessayer » et « Payer plus tard », qui rouvrent le devis.
    ref.read(planSelectionProvider.notifier).selectRenewal();
    ref.read(paymentMethodSelectionProvider.notifier).select(method);
    ref
        .read(paymentControllerProvider.notifier)
        .pay(PaymentRequest(quote: quote, method: method));
    context.go(AppRoutes.paymentProcessingPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final SubscriptionOverview? s = ref
        .watch(subscriptionOverviewProvider)
        .value;
    final DateTime? date = s?.nextDate;
    if (s == null || date == null || !s.renewalDue) {
      return const SizedBox.shrink();
    }
    final AsyncValue<CheckoutQuote> quote = ref.watch(renewalQuoteProvider);
    final CheckoutQuote? q = quote.value;
    final bool noProvider = q != null && q.availableMethods.isEmpty;
    final String day = context.formatDate(date);
    final String message = s.status == SubscriptionStatus.grace
        ? l10n.renewalGrace(s.planName, day)
        : l10n.renewalSoon(s.planName, day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppBanner(
          tone: AppTone.warning,
          message: noProvider ? '$message\n${l10n.paymentNoProvider}' : message,
        ),
        AppSpacing.gapMd,
        AppButton(
          // Le montant est connu avant d'ouvrir la page de paiement.
          label: q == null
              ? l10n.renewalButton
              : l10n.renewalButtonAmount(context.formatMoney(q.amount)),
          isLoading: quote.isLoading,
          onPressed: noProvider
              ? null
              : q != null
              ? () => _renew(q)
              : () {
                  if (quote.error case final Object error) {
                    AppFeedback.showError(context, error);
                  }
                  ref.invalidate(renewalQuoteProvider);
                },
        ),
        AppSpacing.gapXl,
      ],
    );
  }
}
