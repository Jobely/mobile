import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

class AppSummaryEntry {
  const AppSummaryEntry({required this.label, required this.value});

  final String label;
  final String value;
}

/// Carte « libellé / valeur » avec séparateurs (récapitulatifs, reçus).
class AppSummaryCard extends StatelessWidget {
  const AppSummaryCard({required this.entries, super.key});

  final List<AppSummaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < entries.length; i++) ...<Widget>[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    entries[i].label,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  AppSpacing.gapMd,
                  Flexible(
                    child: Text(
                      entries[i].value,
                      textAlign: TextAlign.end,
                      style: context.textStyles.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
