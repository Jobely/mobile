import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/presentation/audit_labels.dart';
import 'package:jobely/features/audit/presentation/providers/audit_providers.dart';

/// Écran 39 · Journal d'audit (opérations sensibles, sans montants).
class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AuditCategory? filter = ref.watch(auditFilterProvider);

    return AppAsyncView<AuditPageData>(
      value: ref.watch(auditProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(auditProvider),
      builder: (BuildContext _, AuditPageData data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.settingsPath),
        title: l10n.auditTitle,
        subtitle: l10n.auditSubtitle,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.sm,
            children: <Widget>[
              for (final AuditCategory? c in <AuditCategory?>[
                null,
                ...AuditCategory.values,
              ])
                ChoiceChip(
                  label: Text(c?.label(l10n) ?? l10n.auditCategoryAll),
                  selected: c == filter,
                  onSelected: (_) =>
                      ref.read(auditFilterProvider.notifier).set(c),
                ),
            ],
          ),
          AppSpacing.gapLg,
          if (data.items.isEmpty)
            SizedBox(
              height: 280,
              child: AppEmptyState(
                emoji: '🧾',
                title: l10n.auditEmptyTitle,
                message: l10n.auditEmptyMessage,
              ),
            )
          else
            AppListCard(
              children: <Widget>[
                for (final AuditEntry e in data.items)
                  AppListRow(
                    title: e.title(l10n),
                    subtitle: <String>[
                      '${e.actor ?? l10n.auditSystem} · '
                          '${context.formatDayTime(e.at)}',
                      if (e.about != null) l10n.auditAbout(e.about!),
                    ].join('\n'),
                    trailing: e.denied
                        ? AppBadge(
                            label: l10n.auditDenied,
                            tone: AppTone.warning,
                          )
                        : e.category == null
                        ? null
                        : AppBadge(label: e.category!.label(l10n)),
                  ),
              ],
            ),
          if (data.nextCursor != null) ...<Widget>[
            AppSpacing.gapMd,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.notifShowMore,
              onPressed: () async {
                try {
                  await ref.read(auditProvider.notifier).loadMore();
                } on Exception catch (e) {
                  if (context.mounted) AppFeedback.showError(context, e);
                }
              },
            ),
          ],
          AppSpacing.gapLg,
          AppFootnote(l10n.auditNote),
        ],
      ),
    );
  }
}
