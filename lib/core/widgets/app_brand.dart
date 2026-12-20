import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/constants/app_assets.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Pictogramme du logo (monochrome, teinté par [color]).
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({required this.color, this.width = 26, super.key});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.brandMark,
      width: width,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
  }
}

/// En-tête de marque : pictogramme sur carré indigo + mot-symbole.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({this.textColor, super.key});

  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: context.l10n.appName,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: AppDimensions.brandBadge,
              height: AppDimensions.brandBadge,
              decoration: BoxDecoration(
                color: context.colors.primary,
                borderRadius: AppRadius.mdAll,
              ),
              alignment: Alignment.center,
              child: AppBrandMark(
                color: context.colors.onPrimary,
                width: AppDimensions.brandMarkWidth,
              ),
            ),
            AppSpacing.gapMd,
            Text(
              context.l10n.appName,
              style: context.textStyles.titleLarge?.copyWith(
                fontSize: 24,
                color: textColor ?? context.colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
