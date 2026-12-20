import 'package:material_ui/material_ui.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/theme/app_semantic_colors.dart';

extension AppContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>()!;
}
