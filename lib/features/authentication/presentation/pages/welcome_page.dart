import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_colors.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_brand.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/features/authentication/presentation/widgets/welcome_floating_card.dart';

/// Écran 1 · Bienvenue. Toujours sombre (identité de marque), quel que soit le thème.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: Builder(
        builder: (BuildContext context) {
          final l10n = context.l10n;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              backgroundColor: AppColors.ink,
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.maxContentWidth,
                    ),
                    child: LayoutBuilder(
                      builder: (BuildContext _, BoxConstraints box) {
                        final double h = box.maxHeight;
                        final double cardWidth = (box.maxWidth * 0.5)
                            .clamp(150, 190)
                            .toDouble();
                        return Stack(
                          children: <Widget>[
                            const Positioned(
                              top: AppSpacing.xl,
                              left: AppSpacing.xl,
                              child: AppBrandHeader(textColor: AppColors.white),
                            ),
                            Positioned(
                              top: h * 0.17,
                              left: 28,
                              child: WelcomeFloatingCard(
                                width: cardWidth,
                                label: l10n.welcomeCardHoursLabel,
                                value: l10n.welcomeCardHoursValue,
                              ),
                            ),
                            Positioned(
                              top: h * 0.31,
                              right: 28,
                              child: WelcomeFloatingCard(
                                width: cardWidth,
                                label: l10n.welcomeCardLeaveLabel,
                                value: l10n.welcomeCardLeaveValue,
                              ),
                            ),
                            Positioned(
                              top: h * 0.45,
                              left: 48,
                              child: WelcomeFloatingCard(
                                width: cardWidth,
                                label: l10n.welcomeCardPayrollLabel,
                                value: l10n.welcomeCardPayrollValue,
                              ),
                            ),
                            Positioned(
                              left: AppSpacing.xl,
                              right: AppSpacing.xl,
                              bottom: AppSpacing.xl,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.welcomeTitle,
                                      style: context.textStyles.displaySmall
                                          ?.copyWith(color: AppColors.white),
                                    ),
                                  ),
                                  AppSpacing.gapMd,
                                  Text(
                                    l10n.welcomeSubtitle,
                                    style: context.textStyles.bodyLarge
                                        ?.copyWith(color: AppColors.onInkMuted),
                                  ),
                                  AppSpacing.gapXl,
                                  AppButton(
                                    label: l10n.welcomeStart,
                                    onPressed: () => context.push(
                                      AppRoutes.createCompanyPath,
                                    ),
                                  ),
                                  AppSpacing.gapSm,
                                  SizedBox(
                                    width: double.infinity,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.white,
                                      ),
                                      onPressed: () =>
                                          context.go(AppRoutes.loginPath),
                                      child: Text(l10n.welcomeHaveAccount),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
