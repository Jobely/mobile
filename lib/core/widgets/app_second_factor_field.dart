import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

/// Code de l'application d'authentification, ou code de secours si l'on n'a
/// plus son téléphone.
class AppSecondFactorField extends StatelessWidget {
  const AppSecondFactorField({
    required this.controller,
    this.enabled = true,
    this.recoveryOnly = false,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;

  /// La page a déjà un champ pour les 6 chiffres.
  final bool recoveryOnly;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: recoveryOnly
        ? context.l10n.mfaRecoveryCodeLabel
        : context.l10n.mfaCodeLabel,
    hint: recoveryOnly ? 'ABCDE-FGHIJ' : null,
    controller: controller,
    enabled: enabled,
    keyboardType: TextInputType.visiblePassword, // ni correction ni suggestion
    textInputAction: TextInputAction.done,
    validator: Validators.secondFactor,
    onSubmitted: onSubmitted,
  );
}
