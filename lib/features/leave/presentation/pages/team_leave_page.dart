import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Écran 31 · Valider les congés de l'équipe (refus avec justification).
class TeamLeavePage extends ConsumerWidget {
  const TeamLeavePage({super.key});

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    LeaveApproval a, {
    required bool approve,
  }) async {
    String? reason;
    if (!approve) {
      reason = await AppReasonSheet.show(
        context,
        title: context.l10n.leaveRefuseTitle,
        fieldLabel: context.l10n.leaveRefuseReason,
        confirmLabel: context.l10n.leaveRefuse,
        destructive: true,
      );
      if (reason == null) return;
    }
    final bool ok = await ref
        .read(leaveDecisionControllerProvider.notifier)
        .decide(requestId: a.id, approve: approve, reason: reason);
    if (!ok && context.mounted) {
      AppFeedback.showError(
        context,
        ref.read(leaveDecisionControllerProvider).error!,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<List<LeaveApproval>> items = ref.watch(
      leaveApprovalsProvider,
    );
    final bool busy = ref.watch(leaveDecisionControllerProvider).isLoading;

    return AppAsyncView<List<LeaveApproval>>(
      value: items,
      onRetry: () => ref.invalidate(leaveApprovalsProvider),
      builder: (BuildContext _, List<LeaveApproval> data) => AppTabPage(
        title: l10n.teamLeaveTitle,
        subtitle: l10n.teamLeavePending(data.length),
        onRefresh: () => ref.refresh(leaveApprovalsProvider.future),
        children: <Widget>[
          if (data.isEmpty)
            SizedBox(
              height: 320,
              child: AppEmptyState(
                emoji: '✅',
                title: l10n.teamLeaveEmptyTitle,
                message: l10n.teamLeaveEmptyMessage,
              ),
            ),
          for (final LeaveApproval a in data) ...<Widget>[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(a.employeeName, style: context.textStyles.titleMedium),
                  Text(
                    '${context.formatDateRange(a.start, a.end)} · ${l10n.daysCount(a.days)}',
                    style: context.textStyles.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (a.conflictNote != null) ...<Widget>[
                    AppSpacing.gapMd,
                    AppBanner(tone: AppTone.warning, message: a.conflictNote!),
                  ],
                  AppSpacing.gapLg,
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.secondary,
                          label: l10n.leaveRefuse,
                          onPressed: busy
                              ? null
                              : () => _decide(context, ref, a, approve: false),
                        ),
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: AppButton(
                          label: l10n.leaveApprove,
                          onPressed: busy
                              ? null
                              : () => _decide(context, ref, a, approve: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.gapMd,
          ],
        ],
      ),
    );
  }
}
