import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';

/// Dernier jour compris ; `endedOn` à `null` : saisie par erreur.
typedef EndChoice = ({DateTime? endedOn});

/// `null` si l'utilisateur renonce.
Future<EndChoice?> showEndCompensationSheet(
  BuildContext context,
  Compensation item,
) => showModalBottomSheet<EndChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _EndForm(item: item),
);

class _EndForm extends StatefulWidget {
  const _EndForm({required this.item});

  final Compensation item;

  @override
  State<_EndForm> createState() => _EndFormState();
}

class _EndFormState extends State<_EndForm> {
  late DateTime _date = _initial;
  bool _mistake = false;

  DateTime get _initial {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime start = widget.item.startsOn;
    return today.isBefore(start) ? start : today;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime start = widget.item.startsOn;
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
          Text(l10n.compensationEndTitle, style: context.textStyles.titleLarge),
          AppSpacing.gapLg,
          if (!_mistake) ...<Widget>[
            AppDateField(
              label: l10n.compensationLastDay,
              value: _date,
              firstDate: start,
              lastDate: DateTime(_initial.year + 5, 12, 31),
              onChanged: (DateTime d) => setState(() => _date = d),
            ),
            AppSpacing.gapLg,
          ],
          AppListCard(
            children: <Widget>[
              AppToggleRow(
                label: l10n.compensationMistake,
                hint: l10n.compensationMistakeHint,
                value: _mistake,
                onChanged: (bool v) => setState(() => _mistake = v),
              ),
            ],
          ),
          AppSpacing.gapMd,
          AppFootnote(l10n.compensationEndNote),
          AppSpacing.gapLg,
          AppButton(
            variant: AppButtonVariant.destructive,
            label: _mistake
                ? l10n.compensationCancelAction
                : l10n.compensationEnd,
            onPressed: () =>
                Navigator.of(context).pop((endedOn: _mistake ? null : _date)),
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
