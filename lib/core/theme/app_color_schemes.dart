import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/theme/app_colors.dart';

abstract final class AppColorSchemes {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.ink,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.neutralSoft,
    onSecondaryContainer: AppColors.neutralText,
    error: AppColors.error,
    onError: AppColors.white,
    errorContainer: AppColors.errorSoft,
    onErrorContainer: AppColors.error,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerHighest: AppColors.neutralSoft,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.border,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.ink,
    primaryContainer: AppColors.darkInfoSoft,
    onPrimaryContainer: AppColors.darkInfo,
    secondary: AppColors.darkText,
    onSecondary: AppColors.ink,
    secondaryContainer: AppColors.darkBorder,
    onSecondaryContainer: AppColors.darkText,
    error: AppColors.darkError,
    onError: AppColors.ink,
    errorContainer: AppColors.darkErrorSoft,
    onErrorContainer: AppColors.darkError,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkText,
    onSurfaceVariant: AppColors.darkTextSecondary,
    surfaceContainerHighest: AppColors.darkBorder,
    outline: AppColors.darkBorderStrong,
    outlineVariant: AppColors.darkBorder,
  );

  /// Fond des écrans (distinct de la surface des cartes et champs).
  static const Color lightBackground = AppColors.background;
  static const Color darkBackground = AppColors.darkBackground;
}
