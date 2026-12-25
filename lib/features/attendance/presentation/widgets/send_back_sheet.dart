import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Renvoyer une déclaration : erreur à rectifier ou désaccord, avec un motif
/// obligatoire que le collaborateur lira. `null` si l'utilisateur annule.
Future<({SendBackKind kind, String reason})?> showSendBackSheet(
  BuildContext context,
) => showModalBottomSheet<({SendBackKind kind, String reason})>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _SendBackForm(),
);

class _SendBackForm extends StatefulWidget {
  const _SendBackForm();

  @override
  State<_SendBackForm> createState() => _SendBackFormState();
}

class _SendBackFormState extends State<_SendBackForm> {
  final TextEditingController _reason = TextEditingController();
  SendBackKind _kind = SendBackKind.correction;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          Text(l10n.sendBackTitle, style: context.textStyles.titleLarge),
          AppSpacing.gapSm,
          RadioGroup<SendBackKind>(
            groupValue: _kind,
            onChanged: (SendBackKind? k) => setState(() => _kind = k ?? _kind),
            child: Column(
              children: <Widget>[
                RadioListTile<SendBackKind>(
                  contentPadding: EdgeInsets.zero,
                  value: SendBackKind.correction,
                  title: Text(l10n.sendBackCorrection),
                  subtitle: Text(l10n.sendBackCorrectionHint),
                ),
                RadioListTile<SendBackKind>(
                  contentPadding: EdgeInsets.zero,
                  value: SendBackKind.dispute,
                  title: Text(l10n.sendBackDispute),
                  subtitle: Text(l10n.sendBackDisputeHint),
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          AppTextField(
            label: l10n.sendBackReason,
            controller: _reason,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapLg,
          AppButton(
            label: l10n.sendBackAction,
            onPressed: reason.isEmpty
                ? null
                : () =>
                      Navigator.of(context).pop((kind: _kind, reason: reason)),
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
