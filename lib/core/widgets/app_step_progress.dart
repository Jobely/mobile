import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_progress_bar.dart';
import 'package:flutter/material.dart';

/// « Étape X sur N » avec barre de progression.
class AppStepProgress extends StatelessWidget {
  const AppStepProgress({
    required this.current,
    required this.total,
    super.key,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final String label = context.l10n.stepProgress(current, total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: context.textStyles.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapSm,
        AppProgressBar(value: current / total, semanticLabel: label),
      ],
    );
  }
}
