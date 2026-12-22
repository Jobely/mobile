import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Critère de saisie (ex. règle de mot de passe). Icône ET couleur changent.
class AppRequirementItem extends StatelessWidget {
  const AppRequirementItem({
    required this.label,
    required this.isMet,
    super.key,
  });

  final String label;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    final Color color = isMet
        ? context.semanticColors.success
        : context.colors.onSurfaceVariant;
    return Row(
      children: <Widget>[
        Icon(
          isMet ? Icons.check_rounded : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: color,
        ),
        AppSpacing.gapSm,
        Expanded(
          child: Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
