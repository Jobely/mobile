import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 30 · Mon équipe : contrôle des heures déclarées.
class TeamPage extends ConsumerWidget {
  const TeamPage({super.key});

  String _range(BuildContext context, LocalTime a, LocalTime b) =>
      '${context.formatTime(TimeOfDay(hour: a.hour, minute: a.minute))} – '
      '${context.formatTime(TimeOfDay(hour: b.hour, minute: b.minute))}';

  Future<void> _confirm(BuildContext context, WidgetRef ref, String id) async {
    final bool ok = await ref
        .read(reviewTimesheetControllerProvider.notifier)
        .confirm(id);
    if (!ok && context.mounted) {
      AppFeedback.showError(
        context,
        ref.read(reviewTimesheetControllerProvider).error!,
      );
    }
  }

  Future<void> _contest(BuildContext context, WidgetRef ref, String id) async {
    final String? reason = await AppReasonSheet.show(
      context,
      title: context.l10n.teamContestTitle,
      fieldLabel: context.l10n.teamContestReason,
      confirmLabel: context.l10n.teamContest,
      destructive: true,
    );
    if (reason == null) return;
    final bool ok = await ref
        .read(reviewTimesheetControllerProvider.notifier)
        .contest(id, reason);
    if (!ok && context.mounted) {
      AppFeedback.showError(
        context,
        ref.read(reviewTimesheetControllerProvider).error!,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<TeamOverview> team = ref.watch(teamOverviewProvider);
    final bool busy = ref.watch(reviewTimesheetControllerProvider).isLoading;

    return AppAsyncView<TeamOverview>(
      value: team,
      onRetry: () => ref.invalidate(teamOverviewProvider),
      builder: (BuildContext _, TeamOverview data) => AppTabPage(
        title: l10n.teamTitle,
        subtitle: data.teamName,
        onRefresh: () => ref.refresh(teamOverviewProvider.future),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.scheduleTitle,
            icon: const Icon(Icons.calendar_view_week_rounded),
            onPressed: () => context.push(AppRoutes.teamSchedulePath),
          ),
        ],
        children: <Widget>[
          Text(
            l10n.teamPendingCount(data.pendingCount),
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapMd,
          if (data.items.isEmpty)
            SizedBox(
              height: 320,
              child: AppEmptyState(
                emoji: '✅',
                title: l10n.teamEmptyTitle,
                message: l10n.teamEmptyMessage,
              ),
            ),
          for (final TeamTimesheet t in data.items) ...<Widget>[
            AppCard(
              onTap: () => context.push(AppRoutes.employeeLocation(t.memberId)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      AppAvatar(
                        name: t.memberName,
                        size: AppDimensions.avatarSm,
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Text(
                          t.memberName,
                          style: context.textStyles.titleMedium,
                        ),
                      ),
                      TimesheetStatusBadge(status: t.entry.status),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Text(
                    '${context.formatWeekdayDayMonthShort(t.entry.date)} · '
                    '${_range(context, t.entry.start, t.entry.end)} · '
                    '${context.formatDuration(t.entry.durationMinutes)}',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (t.disputeReason != null) ...<Widget>[
                    AppSpacing.gapSm,
                    AppBanner(tone: AppTone.warning, message: t.disputeReason!),
                  ],
                  if (t.entry.status == TimesheetStatus.submitted ||
                      t.entry.status == TimesheetStatus.corrected)
                    PermissionGate(
                      permission: AppPermissions.attendanceReview,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.secondary,
                                label: l10n.teamContest,
                                onPressed: busy
                                    ? null
                                    : () => _contest(context, ref, t.entry.id),
                              ),
                            ),
                            AppSpacing.gapMd,
                            Expanded(
                              child: AppButton(
                                label: l10n.teamConfirm,
                                onPressed: busy
                                    ? null
                                    : () => _confirm(context, ref, t.entry.id),
                              ),
                            ),
                          ],
                        ),
                      ),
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
