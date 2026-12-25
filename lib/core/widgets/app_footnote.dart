import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Note d'information discrète (confidentialité, traçabilité).
class AppFootnote extends StatelessWidget {
  const AppFootnote(this.text, {super.key}) : _align = TextAlign.center;

  /// Aide placée sous un titre ou un champ : alignée avec lui.
  const AppFootnote.hint(this.text, {super.key}) : _align = TextAlign.start;

  final String text;
  final TextAlign _align;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: _align,
      style: context.textStyles.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}
