import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

/// « Essayer gratuitement N jours · payer plus tard » (écrans 8, 9 et 15).
/// Invisible tant que le catalogue (donc la durée d'essai) n'est pas chargé.
class StartTrialButton extends ConsumerWidget {
  const StartTrialButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlanCatalog? catalog = ref.watch(planCatalogProvider).value;
    if (catalog == null) return const SizedBox.shrink();
    final bool loading = ref.watch(trialControllerProvider).isLoading;

    return AppButton(
      variant: AppButtonVariant.tertiary,
      label: context.l10n.plansTrialLink(catalog.trialDays),
      isLoading: loading,
      onPressed: () async {
        final bool ok = await ref
            .read(trialControllerProvider.notifier)
            .start();
        if (!context.mounted) return;
        if (ok) {
          context.go(AppRoutes.trialActivatedPath);
        } else {
          AppFeedback.showError(
            context,
            ref.read(trialControllerProvider).error!,
          );
        }
      },
    );
  }
}
