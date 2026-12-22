import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Note d'information discrète (confidentialité, traçabilité).
class AppFootnote extends StatelessWidget {
  const AppFootnote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: context.textStyles.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}
