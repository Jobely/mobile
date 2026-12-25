import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_back_button.dart';

/// Structure commune des pages à formulaire : retour, titre, contenu défilant,
/// zone d'action fixe en bas.
class AppFormPage extends StatelessWidget {
  const AppFormPage({
    required this.children,
    this.title,
    this.subtitle,
    this.onBack,
    this.header,
    this.bottom,
    this.centerContent = false,
    super.key,
  });

  final String? title;
  final String? subtitle;

  /// Aussi appelé par le retour du téléphone quand aucune page n'est ouverte
  /// dessous (sinon il fermerait l'application).
  final VoidCallback? onBack;
  final Widget? header;
  final List<Widget> children;
  final Widget? bottom;

  /// Centre verticalement le contenu (écrans de confirmation).
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    final Widget content = Column(
      crossAxisAlignment: centerContent
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ?header,
        if (title != null) ...<Widget>[
          AppSpacing.gapLg,
          Semantics(
            header: true,
            child: Text(title!, style: context.textStyles.headlineMedium),
          ),
        ],
        if (subtitle != null) ...<Widget>[
          AppSpacing.gapSm,
          Text(
            subtitle!,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
        if (title != null || subtitle != null) AppSpacing.gapXl,
        ...children,
      ],
    );

    final Widget page = Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: Column(
              children: <Widget>[
                if (onBack != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      0,
                    ),
                    child: AppBackButton(onPressed: onBack!),
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (BuildContext _, BoxConstraints box) =>
                        SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.sm,
                            AppSpacing.xl,
                            AppSpacing.xl,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  box.maxHeight - AppSpacing.sm - AppSpacing.xl,
                            ),
                            child: centerContent
                                ? Center(child: content)
                                : content,
                          ),
                        ),
                  ),
                ),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (onBack == null) return page;
    return PopScope(
      canPop: ModalRoute.canPopOf(context) ?? true,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) onBack!();
      },
      child: page,
    );
  }
}
