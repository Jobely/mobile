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
    required this.holiday,
    required this.absences,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color info;
  final Color infoContainer;
  final Color disabled;

  /// Calendrier : jour férié, puis une couleur pour chacun des premiers types
  /// d'absence de l'entreprise.
  final Color holiday;
  final List<Color> absences;

  static const List<Color> _absences = <Color>[
    AppColors.absence1,
    AppColors.absence2,
    AppColors.absence3,
  ];

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.success,
    successContainer: AppColors.successSoft,
    warning: AppColors.warning,
    warningContainer: AppColors.warningSoft,
    info: AppColors.primaryDark,
    infoContainer: AppColors.primarySoft,
    disabled: AppColors.disabled,
    holiday: AppColors.holiday,
    absences: _absences,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.darkSuccess,
    successContainer: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningContainer: AppColors.darkWarningSoft,
    info: AppColors.darkInfo,
    infoContainer: AppColors.darkInfoSoft,
    disabled: AppColors.darkTextSecondary,
    holiday: AppColors.darkHoliday,
    absences: _absences,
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
    Color? holiday,
    List<Color>? absences,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      disabled: disabled ?? this.disabled,
      holiday: holiday ?? this.holiday,
      absences: absences ?? this.absences,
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
      holiday: Color.lerp(holiday, other.holiday, t)!,
      absences: <Color>[
        for (int i = 0; i < absences.length; i++)
          Color.lerp(absences[i], other.absences[i], t)!,
      ],
    );
  }
}
