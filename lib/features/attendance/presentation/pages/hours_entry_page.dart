import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';

/// Détail d'une déclaration : heures, historique complet, correction et
/// annulation tant que le serveur les autorise.
class HoursEntryPage extends ConsumerWidget {
  const HoursEntryPage({required this.entryId, super.key});

  final String entryId;

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    TimesheetEntry entry,
  ) async {
    final l10n = context.l10n;
    final String? reason = await AppReasonSheet.show(
      context,
      title: l10n.hoursCancelTitle,
      fieldLabel: l10n.hoursCancelReason,
      confirmLabel: l10n.hoursCancelAction,
      destructive: true,
    );
    if (reason == null) return;
    await ref
        .read(submitTimesheetControllerProvider.notifier)
        .cancel(entry, reason);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(
      submitTimesheetControllerProvider,
    );
    final bool loading = action.isLoading;

    return AppAsyncView<TimesheetDetails>(
      value: ref.watch(timesheetEntryProvider(entryId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(timesheetEntryProvider(entryId)),
      builder: (BuildContext context, TimesheetDetails data) {
        final TimesheetEntry e = data.entry;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.hoursPath),
          title: l10n.hoursEntryTitle,
          subtitle: context.formatWeekdayDayMonth(e.date),
          bottom: e.editable
              ? AppButton(
                  label: l10n.hoursCorrectAction,
                  onPressed: loading
                      ? null
                      : () =>
                            context.push(AppRoutes.correctHoursLocation(e.id)),
                )
              : null,
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TimesheetStatusBadge.entry(e),
            ),
            AppSpacing.gapMd,
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(
                  label: l10n.hoursRange,
                  value: context.formatHoursRange(
                    e.start,
                    e.end,
                    endsNextDay: e.endsNextDay,
                  ),
                ),
                AppSummaryEntry(
                  label: l10n.declareBreak,
                  value: context.formatDuration(e.breakMinutes),
                ),
                AppSummaryEntry(
                  label: l10n.summaryAmountDuration,
                  value: context.formatDuration(e.durationMinutes),
                ),
                if (e.project != null)
                  AppSummaryEntry(label: l10n.hoursProject, value: e.project!),
                if (e.comment != null)
                  AppSummaryEntry(label: l10n.hoursComment, value: e.comment!),
              ],
            ),
            if (e.onBehalfOf) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                message: l10n.hoursOnBehalf(
                  e.submittedBy ?? l10n.disputeManagerDefault,
                  e.reason ?? '',
                ),
              ),
            ],
            if (action.hasError && !loading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
            ],
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.hoursHistory),
            AppListCard(
              children: <Widget>[
                for (final TimesheetEvent h in data.history.reversed)
                  AppListRow(
                    title: _eventLabel(context, h),
                    subtitle: _eventDetails(context, h),
                  ),
              ],
            ),
            if (e.editable && !e.cancelled) ...<Widget>[
              AppSpacing.gapLg,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: l10n.hoursCancelTitle,
                isLoading: loading,
                onPressed: () => _cancel(context, ref, e),
              ),
            ],
          ],
        );
      },
    );
  }

  String _eventLabel(BuildContext context, TimesheetEvent h) {
    final l10n = context.l10n;
    if (h.type == TimesheetEventType.corrected && h.cancelled) {
      return l10n.hoursEventCancelled;
    }
    return switch (h.type) {
      TimesheetEventType.submitted => l10n.hoursEventSubmitted,
      TimesheetEventType.confirmed => l10n.hoursEventConfirmed,
      TimesheetEventType.disputed => l10n.hoursEventDisputed,
      TimesheetEventType.correctionRequested => l10n.hoursEventRequested,
      TimesheetEventType.corrected => l10n.hoursEventCorrected,
      TimesheetEventType.commented => l10n.hoursEventCommented,
      TimesheetEventType.closed => l10n.hoursEventClosed,
      TimesheetEventType.reopened => l10n.hoursEventReopened,
    };
  }

  String _eventDetails(BuildContext context, TimesheetEvent h) => <String>[
    '${context.formatWeekdayDayMonthShort(h.date)} · '
        '${context.formatHoursRange(h.start, h.end, endsNextDay: h.endsNextDay)}'
        ' · ${context.formatDuration(h.durationMinutes)}',
    <String>[
      if (h.by != null) h.by!,
      context.formatDate(h.at),
      context.formatTime(TimeOfDay.fromDateTime(h.at)),
    ].join(' · '),
    if (h.comment != null) context.l10n.hoursQuote(h.comment!),
  ].join('\n');
}
