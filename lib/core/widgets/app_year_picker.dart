import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Année affichée, avec la précédente et la suivante. [last] : dernière année.
class AppYearPicker extends StatelessWidget {
  const AppYearPicker({
    required this.year,
    required this.onChanged,
    this.last,
    super.key,
  });

  final int year;
  final int? last;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.holidaysPreviousYear,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => onChanged(year - 1),
        ),
        Expanded(
          child: Text(
            '$year',
            textAlign: TextAlign.center,
            style: context.textStyles.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.holidaysNextYear,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: last != null && year >= last!
              ? null
              : () => onChanged(year + 1),
        ),
      ],
    );
  }
}
