import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';

/// Mois affiché, avec son état ; pas de mois à venir.
class AppMonthPicker extends StatelessWidget {
  const AppMonthPicker({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    this.badge,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime now = DateTime.now();
    final bool last = !month.isBefore(DateTime(now.year, now.month));
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.closingPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: onPrevious,
        ),
        Expanded(
          child: Column(
            children: <Widget>[
              Text(
                context.formatMonthYear(month),
                textAlign: TextAlign.center,
                style: context.textStyles.titleMedium,
              ),
              if (badge != null) ...<Widget>[AppSpacing.gapXs, badge!],
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.closingNextMonth,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: last ? null : onNext,
        ),
      ],
    );
  }
}
