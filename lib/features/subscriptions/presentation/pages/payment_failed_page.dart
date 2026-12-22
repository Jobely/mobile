import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/subscriptions/presentation/widgets/start_trial_button.dart';
import 'package:flutter/material.dart';

/// Écran 15 · Échec du paiement.
class PaymentFailedPage extends ConsumerWidget {
  const PaymentFailedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final PaymentMethodType? method = ref.watch(paymentMethodSelectionProvider);

    return AppFormPage(
      centerContent: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            label: l10n.commonRetry,
            onPressed: () {
              ref.read(paymentControllerProvider.notifier).reset();
              context.go(
                method == PaymentMethodType.card
                    ? AppRoutes.cardPaymentPath
                    : AppRoutes.paymentMethodPath,
              );
            },
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.paymentChooseOther,
            onPressed: () {
              ref.read(paymentControllerProvider.notifier).reset();
              context.go(AppRoutes.paymentMethodPath);
            },
          ),
          AppSpacing.gapSm,
          const StartTrialButton(),
        ],
      ),
      children: <Widget>[
        AppStatusView(
          icon: Icons.close_rounded,
          tone: AppTone.error,
          title: l10n.paymentFailedTitle,
          message: l10n.paymentFailedMessage,
        ),
      ],
    );
  }
}
