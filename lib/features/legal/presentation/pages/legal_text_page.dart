import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/presentation/providers/legal_providers.dart';

/// Écran 18 · Politique de confidentialité, ou conditions d'utilisation.
class LegalTextPage extends ConsumerWidget {
  const LegalTextPage({required this.document, super.key});

  final LegalDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final LegalRequest request = (
      document: document,
      locale: Localizations.localeOf(context),
    );

    return AppAsyncView<LegalText>(
      value: ref.watch(legalTextProvider(request)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(legalTextProvider(request)),
      builder: (BuildContext _, LegalText data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.welcomePath),
        title: switch (document) {
          LegalDocument.terms => l10n.termsTitle,
          LegalDocument.privacy => l10n.privacyTitle,
        },
        subtitle: l10n.privacyUpdated(context.formatDate(data.lastUpdated)),
        bottom: AppButton(
          label: l10n.privacyUnderstood,
          onPressed: () => context.popOrGo(AppRoutes.welcomePath),
        ),
        children: <Widget>[
          AppBanner(message: data.summary),
          AppSpacing.gapLg,
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < data.sections.length; i++) ...<Widget>[
                  if (i > 0) const Divider(),
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(
                      data.sections[i].title,
                      style: context.textStyles.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    expandedAlignment: Alignment.centerLeft,
                    children: <Widget>[
                      Text(
                        data.sections[i].body,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
