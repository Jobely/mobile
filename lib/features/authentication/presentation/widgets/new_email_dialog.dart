import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

/// Demande l'adresse correcte. `null` : abandon.
Future<String?> showNewEmailDialog(BuildContext context) => showDialog<String>(
  context: context,
  builder: (_) => const _NewEmailDialog(),
);

class _NewEmailDialog extends StatefulWidget {
  const _NewEmailDialog();

  @override
  State<_NewEmailDialog> createState() => _NewEmailDialogState();
}

class _NewEmailDialogState extends State<_NewEmailDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_email.text.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.emailChangeTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.emailChangeMessage),
              AppSpacing.gapLg,
              AppTextField(
                label: l10n.authEmailLabel,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                validator: Validators.compose(<Validator>[
                  Validators.required,
                  Validators.email,
                ]),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.authSendCode)),
      ],
    );
  }
}
