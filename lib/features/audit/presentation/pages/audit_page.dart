import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/relative_time.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/presentation/providers/audit_providers.dart';

/// Écran 39 · Journal d'audit (opérations sensibles, sans montants).
class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<List<AuditEntry>> entries = ref.watch(
      auditEntriesProvider,
    );

    return AppAsyncView<List<AuditEntry>>(
      value: entries,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(auditEntriesProvider),
      builder: (BuildContext _, List<AuditEntry> data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.settingsPath),
        title: l10n.auditTitle,
        subtitle: l10n.auditSubtitle,
        children: <Widget>[
          if (data.isEmpty)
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
                for (final AuditEntry e in data)
                  AppListRow(
                    title: e.title,
                    subtitle:
                        '${e.actor} · ${formatRelativeTime(context, e.at)}',
                    trailing: AppBadge(
                      label: switch (e.category) {
                        AuditCategory.payroll => l10n.auditCategoryPayroll,
                        AuditCategory.roles => l10n.auditCategoryRoles,
                        AuditCategory.hours => l10n.auditCategoryHours,
                        AuditCategory.access => l10n.auditCategoryAccess,
                        AuditCategory.subscription =>
                          l10n.auditCategorySubscription,
                      },
                      tone: e.category == AuditCategory.payroll
                          ? AppTone.warning
                          : AppTone.neutral,
                    ),
                  ),
              ],
            ),
          AppSpacing.gapLg,
          AppFootnote(l10n.auditNote),
        ],
      ),
    );
  }
}
