import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

/// Écran 10 · Essai activé.
class TrialActivatedPage extends ConsumerWidget {
  const TrialActivatedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final TrialInfo? trial = ref.watch(trialControllerProvider).value;
    if (trial == null) return const Scaffold();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) context.go(AppRoutes.plansPath);
      },
      child: AppFormPage(
        centerContent: true,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppButton(
              label: l10n.commonContinue,
              onPressed: () => context.go(AppRoutes.inviteTeamPath),
            ),
            AppSpacing.gapSm,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.trialChoosePlan,
              onPressed: () => context.go(AppRoutes.plansPath),
            ),
          ],
        ),
        children: <Widget>[
          AppStatusView(
            icon: Icons.schedule_rounded,
            tone: AppTone.info,
            title: l10n.trialActivatedTitle(trial.days),
            message: l10n.trialActivatedMessage(
              context.formatDate(trial.endsAt),
            ),
          ),
        ],
      ),
    );
  }
}
