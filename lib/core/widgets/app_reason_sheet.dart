import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

/// Feuille demandant une justification obligatoire (refus, contestation).
/// Retourne le texte saisi, ou `null` si l'utilisateur annule.
abstract final class AppReasonSheet {
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String fieldLabel,
    required String confirmLabel,
    bool destructive = false,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) => _ReasonForm(
        title: title,
        fieldLabel: fieldLabel,
        confirmLabel: confirmLabel,
        destructive: destructive,
      ),
    );
  }
}

class _ReasonForm extends StatefulWidget {
  const _ReasonForm({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.destructive,
  });

  final String title;
  final String fieldLabel;
  final String confirmLabel;
  final bool destructive;

  @override
  State<_ReasonForm> createState() => _ReasonFormState();
}

class _ReasonFormState extends State<_ReasonForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          Text(widget.title, style: context.textStyles.titleLarge),
          AppSpacing.gapLg,
          AppTextField(
            label: widget.fieldLabel,
            controller: _controller,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapLg,
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (BuildContext _, TextEditingValue v, Widget? __) =>
                AppButton(
                  label: widget.confirmLabel,
                  variant: widget.destructive
                      ? AppButtonVariant.destructive
                      : AppButtonVariant.primary,
                  onPressed: v.text.trim().isEmpty
                      ? null
                      : () => Navigator.of(context).pop(v.text.trim()),
                ),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: context.l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
