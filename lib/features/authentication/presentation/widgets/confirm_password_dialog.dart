import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

/// Exécute une action sensible (salaire, paie). Si le serveur redemande le mot
/// de passe, l'affiche puis recommence une seule fois.
/// [always] : le demande à chaque fois, même s'il vient d'être confirmé.
/// [failure] : l'échec de la dernière tentative.
Future<bool> runWithPassword(
  BuildContext context, {
  required Future<bool> Function() action,
  required Object? Function() failure,
  bool always = false,
}) async {
  if (!always) {
    if (await action()) return true;
    final Object? error = failure();
    final bool needsPassword =
        error is AppFailure && error.type == AppFailureType.stepUpRequired;
    if (!needsPassword || !context.mounted) return false;
  }
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const _ConfirmPasswordDialog(),
  );
  return (confirmed ?? false) && await action();
}

class _ConfirmPasswordDialog extends ConsumerStatefulWidget {
  const _ConfirmPasswordDialog();

  @override
  ConsumerState<_ConfirmPasswordDialog> createState() =>
      _ConfirmPasswordDialogState();
}

class _ConfirmPasswordDialogState
    extends ConsumerState<_ConfirmPasswordDialog> {
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.isEmpty) return;
    final bool ok = await ref
        .read(confirmPasswordControllerProvider.notifier)
        .submit(_password.text);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(confirmPasswordControllerProvider);
    return AlertDialog(
      title: Text(l10n.confirmPasswordTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.confirmPasswordMessage),
            AppSpacing.gapLg,
            AppPasswordField(
              label: l10n.authPasswordLabel,
              controller: _password,
              enabled: !state.isLoading,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (state.hasError && !state.isLoading) ...<Widget>[
              AppSpacing.gapSm,
              Text(
                errorMessage(state.error!, l10n),
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: state.isLoading ? null : _submit,
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}
