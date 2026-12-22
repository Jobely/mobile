import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Page racine d'un onglet (sans Scaffold : la barre de navigation vient du shell).
/// Titre, sous-titre et actions à droite, contenu défilant avec rafraîchissement.
class AppTabPage extends StatelessWidget {
  const AppTabPage({
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const <Widget>[],
    this.onRefresh,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: context.textStyles.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
            ...actions,
          ],
        ),
        AppSpacing.gapXl,
        ...children,
      ],
    );

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.maxContentWidth,
          ),
          child: onRefresh == null
              ? list
              : RefreshIndicator(onRefresh: onRefresh!, child: list),
        ),
      ),
    );
  }
}
