import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_month_picker.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';

/// Premier mois où la cotisation ne s'applique plus ; son premier mois : saisie
/// par erreur. `null` si l'utilisateur renonce.
Future<DateTime?> showEndContributionSheet(
  BuildContext context,
  Contribution item,
) => showModalBottomSheet<DateTime>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _EndForm(item: item),
);

class _EndForm extends StatefulWidget {
  const _EndForm({required this.item});

  final Contribution item;

  @override
  State<_EndForm> createState() => _EndFormState();
}

class _EndFormState extends State<_EndForm> {
  late final DateTime _start = widget.item.startsOn;
  late final DateTime _first = DateTime(_start.year, _start.month + 1);
  late DateTime _from = _initial;
  bool _mistake = false;

  DateTime get _initial {
    final DateTime now = DateTime.now();
    final DateTime month = DateTime(now.year, now.month);
    return month.isBefore(_first) ? _first : month;
  }

  void _move(int months) =>
      setState(() => _from = DateTime(_from.year, _from.month + months));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.contributionEndTitle, style: context.textStyles.titleLarge),
          AppSpacing.gapLg,
          if (!_mistake) ...<Widget>[
            AppFootnote.hint(l10n.contributionEndMonth),
            AppMonthPicker(
              month: _from,
              first: _first,
              last: DateTime(_initial.year + 5, 12),
              onPrevious: () => _move(-1),
              onNext: () => _move(1),
            ),
            AppSpacing.gapLg,
          ],
          AppListCard(
            children: <Widget>[
              AppToggleRow(
                label: l10n.compensationMistake,
                hint: l10n.contributionMistakeHint,
                value: _mistake,
                onChanged: (bool v) => setState(() => _mistake = v),
              ),
            ],
          ),
          AppSpacing.gapMd,
          AppFootnote(l10n.contributionEndNote),
          AppSpacing.gapLg,
          AppButton(
            variant: AppButtonVariant.destructive,
            label: _mistake
                ? l10n.compensationCancelAction
                : l10n.compensationEnd,
            onPressed: () =>
                Navigator.of(context).pop(_mistake ? _start : _from),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonBack,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
