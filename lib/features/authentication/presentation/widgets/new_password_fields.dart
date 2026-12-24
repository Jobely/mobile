import 'package:flutter/material.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/core/widgets/app_requirement_item.dart';

/// Choix d'un mot de passe : saisie, confirmation et règles cochées en direct.
/// À placer dans un `Form`.
class NewPasswordFields extends StatelessWidget {
  const NewPasswordFields({
    required this.label,
    required this.password,
    required this.confirm,
    required this.enabled,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController password;
  final TextEditingController confirm;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppPasswordField(
          label: label,
          controller: password,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          autofillHints: const <String>[AutofillHints.newPassword],
          validator: Validators.compose(<Validator>[
            Validators.required,
            Validators.password,
          ]),
        ),
        AppSpacing.gapLg,
        AppPasswordField(
          label: l10n.authConfirmPasswordLabel,
          controller: confirm,
          enabled: enabled,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.newPassword],
          validator: Validators.compose(<Validator>[
            Validators.required,
            Validators.sameAs(() => password.text),
          ]),
          onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        ),
        AppSpacing.gapLg,
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: password,
          builder: (BuildContext _, TextEditingValue value, Widget? _) {
            return Column(
              children: <Widget>[
                AppRequirementItem(
                  label: l10n.authRuleMinLength(AppLimits.passwordMinLength),
                  isMet: PasswordRules.hasMinLength(value.text),
                ),
                AppSpacing.gapSm,
                AppRequirementItem(
                  label: l10n.authRuleUpperAndDigit,
                  isMet: PasswordRules.hasUpperAndDigit(value.text),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
