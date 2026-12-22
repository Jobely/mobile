import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_colors.dart';

/// Couleurs sémantiques absentes de ColorScheme (succès, alerte, information).
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.info,
    required this.infoContainer,
    required this.disabled,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color info;
  final Color infoContainer;
  final Color disabled;

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.success,
    successContainer: AppColors.successSoft,
    warning: AppColors.warning,
    warningContainer: AppColors.warningSoft,
    info: AppColors.primaryDark,
    infoContainer: AppColors.primarySoft,
    disabled: AppColors.disabled,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.darkSuccess,
    successContainer: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningContainer: AppColors.darkWarningSoft,
    info: AppColors.darkInfo,
    infoContainer: AppColors.darkInfoSoft,
    disabled: AppColors.darkTextSecondary,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? info,
    Color? infoContainer,
    Color? disabled,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
    );
  }
}
