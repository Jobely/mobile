import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';

/// Mois affiché, avec son état ; pas de mois à venir, sauf si [last] le permet.
class AppMonthPicker extends StatelessWidget {
  const AppMonthPicker({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    this.badge,
    this.first,
    this.last,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget? badge;

  /// Limites comprises (premier jour du mois).
  final DateTime? first;
  final DateTime? last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime now = DateTime.now();
    final DateTime end = last ?? DateTime(now.year, now.month);
    final bool atStart = first != null && !month.isAfter(first!);
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.closingPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: atStart ? null : onPrevious,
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
          onPressed: month.isBefore(end) ? onNext : null,
        ),
      ],
    );
  }
}
