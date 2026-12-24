import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_tone.dart';

/// Vue d'erreur commune : réseau (écran 44), accès refusé (écran 45)
/// ou erreur générique. Aucun détail technique n'est affiché.
class AppFailureView extends StatelessWidget {
  const AppFailureView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool canPop = GoRouter.maybeOf(context)?.canPop() ?? false;
    final AppFailure? failure = error is AppFailure
        ? error as AppFailure
        : null;

    if (failure?.type == AppFailureType.forbidden) {
      return Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: AppStatusView(
            icon: Icons.lock_outline_rounded,
            tone: AppTone.warning,
            title: l10n.forbiddenTitle,
            message: l10n.forbiddenMessage,
            extra: Column(
              children: <Widget>[
                if (failure?.permission != null) ...<Widget>[
                  Text(
                    l10n.forbiddenPermission(failure!.permission!),
                    style: context.textStyles.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  AppSpacing.gapXl,
                ],
                AppButton(
                  expanded: false,
                  label: l10n.forbiddenBackHome,
                  onPressed: () => context.go(AppRoutes.homePath),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Module pas encore servi par l'API : ce n'est pas une panne.
    if (failure?.type == AppFailureType.notConfigured) {
      return Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: AppStatusView(
            icon: Icons.schedule_rounded,
            tone: AppTone.info,
            title: l10n.pendingFeatureTitle,
            message: l10n.pendingFeatureMessage,
            extra: canPop
                ? AppButton(
                    expanded: false,
                    variant: AppButtonVariant.tertiary,
                    label: l10n.commonBack,
                    onPressed: () => context.popOrGo(AppRoutes.homePath),
                  )
                : null,
          ),
        ),
      );
    }

    final bool network = failure?.type == AppFailureType.network;
    return Center(
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: AppStatusView(
          icon: network ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
          tone: AppTone.error,
          title: network ? l10n.failureNetworkTitle : l10n.stateErrorTitle,
          message: network
              ? l10n.failureNetworkMessage
              : errorMessage(error, l10n),
          extra: Column(
            children: <Widget>[
              if (onRetry != null)
                AppButton(
                  expanded: false,
                  label: l10n.commonRetry,
                  onPressed: onRetry,
                ),
              if (onRetry != null && canPop) AppSpacing.gapSm,
              if (canPop)
                AppButton(
                  expanded: false,
                  variant: AppButtonVariant.tertiary,
                  label: l10n.commonBack,
                  onPressed: () => context.popOrGo(AppRoutes.homePath),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
