import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Histogramme simple (une série). Les valeurs sont normalisées sur le maximum.
class AppBarChart extends StatelessWidget {
  const AppBarChart({
    required this.values,
    required this.labels,
    this.height = 120,
    this.semanticLabel,
    super.key,
  }) : assert(values.length == labels.length);

  final List<double> values;
  final List<String> labels;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double max = values.fold<double>(
      0,
      (double a, double b) => b > a ? b : a,
    );
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height + 24,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (int i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        height: max == 0 ? 4 : height * values[i] / max,
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                      AppSpacing.gapXs,
                      Text(
                        labels[i],
                        style: context.textStyles.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
