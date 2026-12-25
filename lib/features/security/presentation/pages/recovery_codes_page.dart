import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_text_styles.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_checkbox_field.dart';
import 'package:jobely/core/widgets/app_form_page.dart';

/// Montre les codes de secours, une seule fois. Ils ne sont écrits nulle part :
/// la page ne se ferme qu'après confirmation.
Future<void> showRecoveryCodes(BuildContext context, List<String> codes) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => RecoveryCodesPage(codes: codes),
      ),
    );

class RecoveryCodesPage extends StatefulWidget {
  const RecoveryCodesPage({required this.codes, super.key});

  final List<String> codes;

  @override
  State<RecoveryCodesPage> createState() => _RecoveryCodesPageState();
}

class _RecoveryCodesPageState extends State<RecoveryCodesPage> {
  bool _saved = false;

  Future<void> _copy() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String copied = context.l10n.mfaCodesCopied;
    await Clipboard.setData(ClipboardData(text: widget.codes.join('\n')));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: AppFormPage(
        title: l10n.mfaCodesTitle,
        subtitle: l10n.mfaCodesSubtitle,
        bottom: AppButton(
          label: l10n.mfaCodesDone,
          onPressed: _saved ? () => Navigator.of(context).pop() : null,
        ),
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.md,
                children: <Widget>[
                  for (final String code in widget.codes)
                    Text(
                      code,
                      style: context.textStyles.titleMedium?.copyWith(
                        fontFeatures: AppTextStyles.tabularFigures,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AppSpacing.gapLg,
          AppButton(
            variant: AppButtonVariant.secondary,
            icon: Icons.copy_rounded,
            label: l10n.mfaCodesCopy,
            onPressed: _copy,
          ),
          AppSpacing.gapLg,
          AppCheckboxField(
            label: l10n.mfaCodesSaved,
            value: _saved,
            requiredMessage: l10n.validationRequired,
            onChanged: (bool v) => setState(() => _saved = v),
          ),
        ],
      ),
    );
  }
}
