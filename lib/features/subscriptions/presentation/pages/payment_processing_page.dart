import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

/// Écran 13 · Paiement en cours. Redirige selon le résultat du serveur ;
/// le retour arrière est bloqué pendant le traitement.
class PaymentProcessingPage extends ConsumerStatefulWidget {
  const PaymentProcessingPage({super.key});

  @override
  ConsumerState<PaymentProcessingPage> createState() =>
      _PaymentProcessingPageState();
}

class _PaymentProcessingPageState extends ConsumerState<PaymentProcessingPage> {
  @override
  void initState() {
    super.initState();
    // Le résultat peut déjà être connu quand la page s'affiche.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _route(ref.read(paymentControllerProvider)),
    );
  }

  void _route(AsyncValue<PaymentReceipt?> state) {
    if (!mounted || state.isLoading) return;
    if (state.hasError) {
      context.go(AppRoutes.paymentFailedPath);
    } else if (state.value != null) {
      context.go(AppRoutes.subscriptionActivatedPath);
    } else {
      context.go(AppRoutes.paymentMethodPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<PaymentReceipt?>>(
      paymentControllerProvider,
      (AsyncValue<PaymentReceipt?>? _, AsyncValue<PaymentReceipt?> next) =>
          _route(next),
    );
    final l10n = context.l10n;
    final PaymentController payment = ref.read(
      paymentControllerProvider.notifier,
    );
    final bool hosted = payment.isHosted;
    return PopScope(
      canPop: false,
      child: AppFormPage(
        centerContent: true,
        bottom: hosted
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AppButton(
                    variant: AppButtonVariant.secondary,
                    label: l10n.paymentReopen,
                    onPressed: payment.reopen,
                  ),
                  AppSpacing.gapSm,
                  AppButton(
                    variant: AppButtonVariant.tertiary,
                    label: l10n.paymentStopWaiting,
                    onPressed: payment.stopWaiting,
                  ),
                ],
              )
            : null,
        children: <Widget>[
          AppStatusView.loading(
            title: l10n.paymentProcessingTitle,
            message: hosted
                ? l10n.paymentHostedWaiting
                : l10n.paymentProcessingMessage,
          ),
        ],
      ),
    );
  }
}
