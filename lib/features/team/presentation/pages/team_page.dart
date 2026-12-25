import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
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
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/send_back_sheet.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 30 · Mon équipe : collaborateurs et contrôle des heures déclarées.
class TeamPage extends ConsumerWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final Widget members = AppListCard(
      children: <Widget>[
        AppListRow(
          title: l10n.membersTitle,
          leading: const AppIconBadge(icon: Icons.groups_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.membersPath),
        ),
        if (ref.can(AppPermissions.attendanceClosePeriod))
          AppListRow(
            title: l10n.closingTitle,
            leading: const AppIconBadge(icon: Icons.event_available_outlined),
            showChevron: true,
            onTap: () => context.push(AppRoutes.monthClosingPath),
          ),
        if (ref.can(AppPermissions.leaveReview))
          AppListRow(
            title: l10n.teamLeaveTitle,
            leading: const AppIconBadge(icon: Icons.event_busy_outlined),
            showChevron: true,
            onTap: () => context.go(AppRoutes.teamLeavePath),
          ),
        if (ref.can(AppPermissions.payrollEstimateView)) ...<Widget>[
          AppListRow(
            title: l10n.payMonthTitle,
            leading: const AppIconBadge(icon: Icons.receipt_long_outlined),
            showChevron: true,
            onTap: () => context.go(AppRoutes.payMonthPath),
          ),
          AppListRow(
            title: l10n.compensationsTitle,
            leading: const AppIconBadge(icon: Icons.payments_outlined),
            showChevron: true,
            onTap: () => context.go(AppRoutes.compensationsPath),
          ),
        ],
        if (ref.can(AppPermissions.leaveManageTypes))
          AppListRow(
            title: l10n.leaveSettingsTitle,
            leading: const AppIconBadge(icon: Icons.tune_rounded),
            showChevron: true,
            onTap: () => context.push(AppRoutes.leaveSettingsPath),
          ),
      ],
    );
    // Consulter les fiches n'implique pas de contrôler les heures.
    if (!ref.can(AppPermissions.attendanceReview)) {
      return AppTabPage(title: l10n.teamTitle, children: <Widget>[members]);
    }

    return AppAsyncView<TeamOverview>(
      value: ref.watch(teamOverviewProvider),
      onRetry: () => ref.invalidate(teamOverviewProvider),
      builder: (BuildContext _, TeamOverview data) => AppTabPage(
        title: l10n.teamTitle,
        onRefresh: () => ref.refresh(teamOverviewProvider.future),
        children: <Widget>[
          members,
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.teamPendingCount(data.pendingCount)),
          if (data.pending.isEmpty)
            SizedBox(
              height: 220,
              child: AppEmptyState(
                emoji: '✅',
                title: l10n.teamEmptyTitle,
                message: l10n.teamEmptyMessage,
              ),
            ),
          for (final TeamTimesheet t in data.pending) ...<Widget>[
            _TimesheetCard(t),
            AppSpacing.gapMd,
          ],
          if (data.waiting.isNotEmpty) ...<Widget>[
            AppSpacing.gapMd,
            AppSectionHeader(title: l10n.teamWaiting),
            for (final TeamTimesheet t in data.waiting) ...<Widget>[
              _TimesheetCard(t),
              AppSpacing.gapMd,
            ],
          ],
        ],
      ),
    );
  }
}

class _TimesheetCard extends ConsumerWidget {
  const _TimesheetCard(this.item);

  final TeamTimesheet item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final TimesheetEntry e = item.entry;
    final bool busy = ref.watch(hoursControllerProvider).isLoading;

    Future<void> run(Future<bool> Function(HoursController) action) async {
      final bool ok = await action(ref.read(hoursControllerProvider.notifier));
      if (ok || !context.mounted) return;
      final Object? error = ref.read(hoursControllerProvider).error;
      if (error != null) AppFeedback.showError(context, error);
    }

    return AppCard(
      onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppAvatar(name: item.memberName, size: AppDimensions.avatarSm),
              AppSpacing.gapMd,
              Expanded(
                child: Text(
                  item.memberName,
                  style: context.textStyles.titleMedium,
                ),
              ),
              TimesheetStatusBadge.entry(e),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            '${context.formatWeekdayDayMonthShort(e.date)} · '
            '${context.formatHoursRange(e.start, e.end, endsNextDay: e.endsNextDay)} · '
            // Insécable : « 7 h 30 » ne se coupe pas en fin de ligne.
            '${context.formatDuration(e.durationMinutes).replaceAll(' ', '\u00A0')}',
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (item.lastComment != null) ...<Widget>[
            AppSpacing.gapSm,
            AppBanner(message: l10n.hoursQuote(item.lastComment!)),
          ],
          if (!e.canConfirm && e.canContest) ...<Widget>[
            AppSpacing.gapSm,
            Text(l10n.teamNeedsOther, style: context.textStyles.bodySmall),
          ],
          if (e.canConfirm || (e.canSendBack && !e.needsAnswer))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  if (e.canSendBack)
                    Expanded(
                      child: AppButton(
                        variant: AppButtonVariant.secondary,
                        label: l10n.sendBackAction,
                        onPressed: busy
                            ? null
                            : () async {
                                final ({SendBackKind kind, String reason})? r =
                                    await showSendBackSheet(context);
                                if (r == null) return;
                                await run(
                                  (HoursController c) =>
                                      c.sendBack(e, r.kind, r.reason),
                                );
                              },
                      ),
                    ),
                  if (e.canSendBack && e.canConfirm) AppSpacing.gapMd,
                  if (e.canConfirm)
                    Expanded(
                      child: AppButton(
                        label: l10n.teamConfirm,
                        onPressed: busy
                            ? null
                            : () => run((HoursController c) => c.confirm(e)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
