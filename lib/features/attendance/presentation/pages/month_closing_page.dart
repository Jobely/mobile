import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/hours_list.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Récapitulatif d'un mois, ce qui empêche de le clôturer, clôture et
/// réouverture.
class MonthClosingPage extends ConsumerWidget {
  const MonthClosingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<MonthSummary>(
        value: ref.watch(monthSummaryProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(monthSummaryProvider),
        builder: (BuildContext context, MonthSummary data) =>
            _MonthView(data: data),
      );
}

/// Le mois d'un collaborateur, ouvert depuis le récapitulatif.
class MemberMonthPage extends ConsumerWidget {
  const MemberMonthPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final MonthSummary? month = ref.watch(monthSummaryProvider).value;
    return AppAsyncView<WeekHours>(
      value: ref.watch(memberMonthProvider(employeeId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(memberMonthProvider(employeeId)),
      builder: (BuildContext context, WeekHours data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.monthClosingPath),
        title: month?.members
            .where((MonthMember m) => m.id == employeeId)
            .firstOrNull
            ?.name,
        subtitle: context.formatMonthYear(data.weekStart),
        children: <Widget>[
          if (data.entries.isEmpty)
            AppBanner(message: l10n.closingNoHours)
          else ...<Widget>[
            HoursList(entries: data.entries),
            AppSpacing.gapMd,
            AppFootnote(
              l10n.hoursTotalDeclared(
                context.formatDuration(data.declaredMinutes),
              ),
            ),
          ],
          if (month != null &&
              !month.closed &&
              ref.can(AppPermissions.attendanceReview)) ...<Widget>[
            AppSpacing.gapLg,
            AppButton(
              label: l10n.declareTitle,
              icon: Icons.add_rounded,
              onPressed: () =>
                  context.push(AppRoutes.declareForLocation(employeeId)),
            ),
          ],
        ],
      ),
    );
  }
}

class _MonthView extends ConsumerWidget {
  const _MonthView({required this.data});

  final MonthSummary data;

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final DateTime month = ref.read(monthCursorProvider);
    final bool ok = await AppDialog.confirm(
      context,
      title: l10n.closingConfirmTitle(context.formatMonthYear(month)),
      message: <String>[
        if (data.withoutHours > 0) l10n.closingWithoutHours(data.withoutHours),
        if (data.pendingAbsences > 0)
          l10n.closingPendingAbsences(data.pendingAbsences),
        l10n.closingConfirmMessage,
      ].join('\n\n'),
      confirmLabel: l10n.closingConfirmAction,
    );
    if (ok) await ref.read(hoursControllerProvider.notifier).closeMonth(month);
  }

  Future<void> _reopen(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final DateTime month = ref.read(monthCursorProvider);
    final String? reason = await AppReasonSheet.show(
      context,
      title: l10n.closingReopen,
      fieldLabel: l10n.closingReopenReason,
      confirmLabel: l10n.closingReopen,
    );
    if (reason == null) return;
    await ref.read(hoursControllerProvider.notifier).reopenMonth(month, reason);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(hoursControllerProvider);
    final bool loading = action.isLoading;
    final int more = data.pendingCount - data.pending.length;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.teamPath),
      title: l10n.closingTitle,
      bottom: data.closed
          ? (data.canReopen
                ? AppButton(
                    variant: AppButtonVariant.secondary,
                    label: l10n.closingReopen,
                    isLoading: loading,
                    onPressed: () => _reopen(context, ref),
                  )
                : null)
          : AppButton(
              label: l10n.closingAction,
              isLoading: loading,
              onPressed: data.canClose ? () => _close(context, ref) : null,
            ),
      children: <Widget>[
        _MonthPicker(closed: data.closed),
        AppSpacing.gapLg,
        if (action.hasError && !loading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapMd,
        ],
        if (!data.ended) ...<Widget>[
          AppBanner(message: l10n.closingNotEnded),
          AppSpacing.gapMd,
        ],
        if (data.pendingAbsences > 0) ...<Widget>[
          AppBanner(
            tone: AppTone.warning,
            message: l10n.closingPendingAbsences(data.pendingAbsences),
          ),
          AppSpacing.gapMd,
        ],
        if (data.absencesChanged) ...<Widget>[
          AppBanner(
            tone: AppTone.warning,
            message: l10n.closingAbsencesChanged,
          ),
          AppSpacing.gapMd,
        ],
        AppSummaryCard(
          entries: <AppSummaryEntry>[
            AppSummaryEntry(
              label: l10n.closingTotal,
              value: context.formatDuration(data.totalMinutes),
            ),
            if (!data.closed)
              AppSummaryEntry(
                label: l10n.closingPending,
                value: '${data.pendingCount}',
              ),
          ],
        ),
        if (data.pending.isNotEmpty) ...<Widget>[
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.closingPendingTitle),
          AppListCard(
            children: <Widget>[
              for (final MonthPending p in data.pending)
                AppListRow(
                  title: p.name,
                  subtitle: context.formatWeekdayDayMonthShort(p.date),
                  trailing: TimesheetStatusBadge(status: p.status),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.hoursEntryLocation(p.id)),
                ),
            ],
          ),
          if (more > 0) ...<Widget>[
            AppSpacing.gapSm,
            AppFootnote(l10n.closingMore(more)),
          ],
        ],
        if (data.members.isNotEmpty) ...<Widget>[
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.membersTitle),
          AppListCard(
            children: <Widget>[
              for (final MonthMember m in data.members)
                AppListRow(
                  title: m.name,
                  subtitle: _subtitle(context, m),
                  trailing: m.isEmpty
                      ? null
                      : Text(
                          context.formatDuration(m.minutes),
                          style: context.textStyles.titleSmall,
                        ),
                  showChevron: true,
                  onTap: () =>
                      context.push(AppRoutes.memberMonthLocation(m.id)),
                ),
            ],
          ),
        ],
        if (data.history.isNotEmpty) ...<Widget>[
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.hoursHistory),
          AppListCard(
            children: <Widget>[
              for (final MonthEvent e in data.history.reversed)
                AppListRow(
                  title: e.reopened
                      ? l10n.closingEventReopened
                      : l10n.closingStatusClosed,
                  subtitle: <String>[
                    <String>[
                      if (e.by != null) e.by!,
                      context.formatDate(e.at),
                      context.formatTime(TimeOfDay.fromDateTime(e.at)),
                    ].join(' · '),
                    if (e.comment != null) l10n.hoursQuote(e.comment!),
                  ].join('\n'),
                ),
            ],
          ),
        ],
        if (data.closed && !data.canReopen) ...<Widget>[
          AppSpacing.gapLg,
          AppFootnote(l10n.closingOwnerOnly),
        ],
      ],
    );
  }
}

/// « Aucune heure déclarée », puis une ligne par type d'absence.
String? _subtitle(BuildContext context, MonthMember m) {
  final l10n = context.l10n;
  final List<String> lines = <String>[
    if (m.isEmpty) l10n.closingNoHours,
    for (final MonthAbsence a in m.absences)
      '${a.typeName ?? l10n.leaveTypeHidden} · ${context.formatDays(a.days)}',
  ];
  return lines.isEmpty ? null : lines.join('\n');
}

/// Mois affiché et son état ; pas de mois à venir.
class _MonthPicker extends ConsumerWidget {
  const _MonthPicker({required this.closed});

  final bool closed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final DateTime month = ref.watch(monthCursorProvider);
    final MonthCursor cursor = ref.read(monthCursorProvider.notifier);
    final DateTime now = DateTime.now();
    final bool last = !month.isBefore(DateTime(now.year, now.month));
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.closingPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: cursor.previous,
        ),
        Expanded(
          child: Column(
            children: <Widget>[
              Text(
                context.formatMonthYear(month),
                textAlign: TextAlign.center,
                style: context.textStyles.titleMedium,
              ),
              AppSpacing.gapXs,
              AppBadge(
                label: closed ? l10n.closingStatusClosed : l10n.closingOpen,
                tone: closed ? AppTone.success : AppTone.neutral,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.closingNextMonth,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: last ? null : cursor.next,
        ),
      ],
    );
  }
}
