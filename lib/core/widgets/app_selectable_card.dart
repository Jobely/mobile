import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Carte à choix unique : bordure renforcée quand elle est sélectionnée,
/// avec pastille radio optionnelle (moyens de paiement).
class AppSelectableCard extends StatelessWidget {
  const AppSelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
    this.showRadio = false,
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final bool showRadio;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: showRadio
              ? Row(
                  children: <Widget>[
                    _RadioDot(selected: selected),
                    const SizedBox(width: 12),
                    Expanded(child: child),
                  ],
                )
              : child,
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color color = selected
        ? context.colors.primary
        : context.semanticColors.disabled;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            )
          : null,
    );
  }
}
