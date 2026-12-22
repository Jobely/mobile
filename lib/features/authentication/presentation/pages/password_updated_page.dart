import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';

/// Écran 6 · Mot de passe mis à jour.
class PasswordUpdatedPage extends StatelessWidget {
  const PasswordUpdatedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppFormPage(
      centerContent: true,
      bottom: AppButton(
        label: l10n.authLoginButton,
        onPressed: () => context.go(AppRoutes.loginPath),
      ),
      children: <Widget>[
        Container(
          width: AppDimensions.successBadge,
          height: AppDimensions.successBadge,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.semanticColors.successContainer,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 40,
            color: context.semanticColors.success,
          ),
        ),
        AppSpacing.gapLg,
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l10n.authUpdatedTitle,
            style: context.textStyles.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        AppSpacing.gapSm,
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 290),
          child: Text(
            l10n.authUpdatedMessage,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
