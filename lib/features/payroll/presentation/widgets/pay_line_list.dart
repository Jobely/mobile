import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';

/// Lignes d'une paie : intitulé, origine du montant, montant.
class PayLineList extends StatelessWidget {
  const PayLineList({required this.lines, this.onTap, super.key});

  final List<PayLine> lines;
  final ValueChanged<PayLine>? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppListCard(
      children: <Widget>[
        for (final PayLine line in lines)
          AppListRow(
            title: line.title(context),
            subtitle: <String>[
              ...line.details(context),
              if (line.overridden && line.kind == PayLineKind.adjustment)
                l10n.payLineDismissed(context.formatMoney(line.proposed!))
              else if (line.overridden && line.proposed != null)
                l10n.payLineChanged(context.formatMoney(line.proposed!)),
              if (line.reason != null) l10n.hoursQuote(line.reason!),
            ].join('\n').nullIfEmpty,
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                line.amount == null
                    ? l10n.payLineToFill
                    : context.formatMoney(line.amount!),
                textAlign: TextAlign.end,
                style: context.textStyles.titleSmall?.copyWith(
                  color: line.amount == null ? context.colors.error : null,
                ),
              ),
            ),
            showChevron: onTap != null,
            onTap: onTap == null ? null : () => onTap!(line),
          ),
      ],
    );
  }
}

/// « Total à payer » mis en avant sous les lignes.
class PayTotal extends StatelessWidget {
  const PayTotal({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.lg,
    ),
    child: Row(
      children: <Widget>[
        Expanded(child: Text(label, style: context.textStyles.titleMedium)),
        AppSpacing.gapMd,
        Text(value, style: context.textStyles.titleLarge),
      ],
    ),
  );
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
