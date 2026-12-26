import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Histogramme simple (une série). Les valeurs sont normalisées sur le maximum.
class AppBarChart extends StatelessWidget {
  const AppBarChart({
    required this.values,
    required this.labels,
    this.valueLabels,
    this.maxBarWidth = double.infinity,
    this.height = 120,
    this.semanticLabel,
    super.key,
  }) : assert(values.length == labels.length),
       assert(valueLabels == null || valueLabels.length == values.length);

  final List<double> values;
  final List<String> labels;

  /// Valeur écrite au-dessus de chaque barre (vide : rien à écrire).
  final List<String>? valueLabels;
  final double maxBarWidth;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double max = values.fold<double>(
      0,
      (double a, double b) => b > a ? b : a,
    );
    // Les textes grandissent avec le réglage du téléphone.
    final double line = MediaQuery.textScalerOf(context).scale(20) + 4;
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height + line * (valueLabels == null ? 1 : 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (int i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: valueLabels == null ? AppSpacing.sm : 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      if (valueLabels != null) ...<Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            valueLabels![i],
                            style: context.textStyles.labelMedium,
                          ),
                        ),
                        AppSpacing.gapXs,
                      ],
                      Container(
                        height: max == 0 ? 4 : height * values[i] / max,
                        constraints: BoxConstraints(maxWidth: maxBarWidth),
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                      AppSpacing.gapXs,
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[i],
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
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
