import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Barre de progression arrondie (étapes, capacité).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    required this.value,
    this.height = 6,
    this.trackColor,
    this.semanticLabel,
    super.key,
  });

  /// Entre 0 et 1.
  final double value;
  final double height;
  final Color? trackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0, 1).toDouble();
    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: AppRadius.pillAll,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColoredBox(color: trackColor ?? context.colors.outlineVariant),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: clamped,
                  child: ColoredBox(color: context.colors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
