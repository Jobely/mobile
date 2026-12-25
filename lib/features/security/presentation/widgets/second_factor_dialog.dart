import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_second_factor_field.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';

/// Demande un code, puis exécute [action] ; reste ouvert tant qu'elle échoue
/// (`null`). `null` : abandon.
Future<T?> askSecondFactor<T extends Object>(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required Future<T?> Function(SecurityController controller, String code)
  action,
}) => showDialog<T>(
  context: context,
  builder: (_) => _SecondFactorDialog<T>(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    action: action,
  ),
);

class _SecondFactorDialog<T extends Object> extends ConsumerStatefulWidget {
  const _SecondFactorDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.action,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Future<T?> Function(SecurityController controller, String code) action;

  @override
  ConsumerState<_SecondFactorDialog<T>> createState() =>
      _SecondFactorDialogState<T>();
}

class _SecondFactorDialogState<T extends Object>
    extends ConsumerState<_SecondFactorDialog<T>> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    T? result;
    final bool ok = await runWithPassword(
      context,
      action: () async {
        result = await widget.action(
          ref.read(securityControllerProvider.notifier),
          _code.text.trim(),
        );
        return result != null;
      },
      failure: () => ref.read(securityControllerProvider).error,
    );
    if (ok && mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(securityControllerProvider);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(widget.message),
              AppSpacing.gapLg,
              AppSecondFactorField(
                controller: _code,
                enabled: !state.isLoading,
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
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: state.isLoading ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
