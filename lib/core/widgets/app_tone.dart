import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Ton sémantique partagé par les badges et bandeaux.
enum AppTone { neutral, success, warning, error, info }

extension AppToneColors on AppTone {
  /// (fond, premier plan) selon le thème courant.
  (Color, Color) colors(BuildContext context) => switch (this) {
        AppTone.neutral => (
            context.colors.secondaryContainer,
            context.colors.onSecondaryContainer,
          ),
        AppTone.success => (
            context.semanticColors.successContainer,
            context.semanticColors.success,
          ),
        AppTone.warning => (
            context.semanticColors.warningContainer,
            context.semanticColors.warning,
          ),
        AppTone.error => (
            context.colors.errorContainer,
            context.colors.onErrorContainer,
          ),
        AppTone.info => (
            context.semanticColors.infoContainer,
            context.semanticColors.info,
          ),
      };
}
