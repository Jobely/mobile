import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jobely/core/theme/app_color_schemes.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_semantic_colors.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(
    AppColorSchemes.light,
    AppSemanticColors.light,
    AppColorSchemes.lightBackground,
  );

  static ThemeData dark() => _build(
    AppColorSchemes.dark,
    AppSemanticColors.dark,
    AppColorSchemes.darkBackground,
  );

  /// Barres du système lisibles sur le fond du thème. Une page au fond différent
  /// (accueil) impose la sienne ; une barre de titre aussi.
  static SystemUiOverlayStyle systemBars(ThemeData theme) {
    final Brightness icons = theme.brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: theme.brightness, // iOS : luminosité du fond.
      systemNavigationBarColor: theme.colorScheme.surface,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    AppSemanticColors semantic,
    Color background,
  ) {
    final TextTheme textTheme = AppTextStyles.textTheme(scheme);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: color, width: width),
        );

    const ButtonStyle buttonBase = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(AppDimensions.minTouchTarget, AppDimensions.buttonHeight),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(AppTextStyles.button),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTextStyles.fontFamily,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[semantic],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: border(scheme.outline),
        enabledBorder: border(scheme.outline),
        focusedBorder: border(scheme.primary, 1.6),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 1.6),
        disabledBorder: border(scheme.outlineVariant),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
      ),
      filledButtonTheme: const FilledButtonThemeData(style: buttonBase),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonBase.copyWith(
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: scheme.outline),
          ),
        ),
      ),
      textButtonTheme: const TextButtonThemeData(style: buttonBase),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }
}
