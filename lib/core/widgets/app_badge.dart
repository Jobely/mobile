import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_tone.dart';

/// Le libellé est toujours écrit : la couleur ne suffit jamais seule.
class AppBadge extends StatelessWidget {
  const AppBadge({required this.label, this.tone = AppTone.neutral, super.key});

  final String label;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = tone.colors(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillAll),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          label,
          style: context.textStyles.labelMedium?.copyWith(color: fg),
        ),
      ),
    );
  }
}
