import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

/// Confirme l'essai auprès du serveur, puis l'annonce.
Future<void> startTrial(BuildContext context, WidgetRef ref) async {
  final bool ok = await ref.read(trialControllerProvider.notifier).start();
  if (!context.mounted) return;
  if (ok) {
    context.go(AppRoutes.trialActivatedPath);
  } else {
    AppFeedback.showError(context, ref.read(trialControllerProvider).error!);
  }
}

/// « Essayer gratuitement N jours · payer plus tard » (écrans 8, 9 et 15).
/// Invisible tant que le catalogue (donc la durée d'essai) n'est pas chargé
/// ou qu'aucun essai n'est en cours.
class StartTrialButton extends ConsumerWidget {
  const StartTrialButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? days = ref.watch(planCatalogProvider).value?.trialDays;
    if (days == null) return const SizedBox.shrink();
    final bool loading = ref.watch(trialControllerProvider).isLoading;

    return AppButton(
      variant: AppButtonVariant.tertiary,
      label: context.l10n.plansTrialLink(days),
      isLoading: loading,
      onPressed: () => startTrial(context, ref),
    );
  }
}
