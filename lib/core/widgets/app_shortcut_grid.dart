import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_card_grid.dart';
import 'package:jobely/core/widgets/app_list.dart';

class AppShortcut {
  const AppShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
    this.caption,
  });

  final IconData icon;
  final String label;
  final String? caption;
  final VoidCallback onTap;
}

/// Raccourcis en cartes, trois par ligne ; moins si le texte est agrandi.
class AppShortcutGrid extends StatelessWidget {
  const AppShortcutGrid({required this.items, super.key});

  final List<AppShortcut> items;

  @override
  Widget build(BuildContext context) => AppCardGrid(
    children: <Widget>[for (final AppShortcut i in items) _ShortcutCard(i)],
  );
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard(this.item);

  final AppShortcut item;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: AppCard(
      onTap: item.onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: <Widget>[
          AppIconBadge(icon: item.icon),
          AppSpacing.gapSm,
          Text(
            item.label,
            textAlign: TextAlign.center,
            style: context.textStyles.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              // « Abonnement » tient ainsi sur un tiers de petit écran.
              letterSpacing: 0,
            ),
          ),
          if (item.caption != null)
            Text(
              item.caption!,
              textAlign: TextAlign.center,
              style: context.textStyles.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    ),
  );
}
