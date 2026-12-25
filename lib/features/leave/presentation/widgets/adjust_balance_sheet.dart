import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

/// Ajouter ou retirer des jours, avec un motif que le collaborateur lira.
/// `null` si l'utilisateur annule.
Future<LeaveAdjustment?> showAdjustBalanceSheet(
  BuildContext context,
  LeaveAccount account,
) => showModalBottomSheet<LeaveAdjustment>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _AdjustForm(account: account),
);

class _AdjustForm extends StatefulWidget {
  const _AdjustForm({required this.account});

  final LeaveAccount account;

  @override
  State<_AdjustForm> createState() => _AdjustFormState();
}

class _AdjustFormState extends State<_AdjustForm> {
  static const double _maxDays = 999;

  final TextEditingController _days = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  late String _typeId = widget.account.balances.first.typeId;
  bool _add = true;

  @override
  void dispose() {
    _days.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final double? days = parseDays(_days.text, max: _maxDays);
    final String reason = _reason.text.trim();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.leaveAdjust, style: context.textStyles.titleLarge),
          AppSpacing.gapLg,
          if (widget.account.balances.length > 1) ...<Widget>[
            AppDropdown<String>(
              label: l10n.leaveType,
              value: _typeId,
              items: <AppDropdownItem<String>>[
                for (final LeaveBalance b in widget.account.balances)
                  AppDropdownItem<String>(value: b.typeId, label: b.name),
              ],
              onChanged: (String? id) =>
                  setState(() => _typeId = id ?? _typeId),
            ),
            AppSpacing.gapLg,
          ],
          AppSegmentedControl<bool>(
            segments: <AppSegment<bool>>[
              AppSegment<bool>(value: true, label: l10n.leaveAdjustAdd),
              AppSegment<bool>(value: false, label: l10n.leaveAdjustRemove),
            ],
            selected: _add,
            onChanged: (bool v) => setState(() => _add = v),
          ),
          AppSpacing.gapLg,
          AppTextField(
            label: l10n.leaveAdjustDays,
            controller: _days,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.days(max: _maxDays),
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapLg,
          AppTextField(
            label: l10n.leaveAdjustReason,
            hint: l10n.leaveAdjustReasonHint,
            controller: _reason,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapLg,
          AppButton(
            label: l10n.commonSave,
            onPressed: days == null || reason.isEmpty
                ? null
                : () => Navigator.of(context).pop(
                    LeaveAdjustment(
                      employeeId: widget.account.employeeId,
                      typeId: _typeId,
                      days: _add ? days : -days,
                      reason: reason,
                    ),
                  ),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
