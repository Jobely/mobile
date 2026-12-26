import 'package:flutter/material.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_tone.dart';

/// Chiffre en direct sur fond coloré. [value] est `null` tant qu'il est inconnu.
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
    this.tone = AppTone.neutral,
    super.key,
  });

  final IconData icon;
  final int? value;
  final String label;
  final VoidCallback onTap;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = tone.colors(context);
    return Semantics(
      button: true,
      child: Material(
        color: bg,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 22, color: fg),
                AppSpacing.gapSm,
                AnimatedSwitcher(
                  duration: AppDurations.medium,
                  child: Text(
                    value == null ? '–' : '$value',
                    key: ValueKey<int?>(value),
                    style: context.textStyles.headlineMedium?.copyWith(
                      color: fg,
                    ),
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  label,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: context.colors.onSurface,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
