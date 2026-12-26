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
import 'package:jobely/features/attendance/presentation/widgets/send_back_sheet.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';

/// Écran 24 · Une déclaration : heures, historique complet, réponse du
/// collaborateur et contrôle du chef d'équipe. Le serveur décide des actions.
class HoursEntryPage extends ConsumerWidget {
  const HoursEntryPage({required this.entryId, super.key});

  final String entryId;

  Future<void> _askReason(
    BuildContext context, {
    required String title,
    required String label,
    required String confirm,
    required Future<bool> Function(String reason) action,
    bool destructive = false,
  }) async {
    final String? reason = await AppReasonSheet.show(
      context,
      title: title,
      fieldLabel: label,
      confirmLabel: confirm,
      destructive: destructive,
    );
    if (reason != null) await action(reason);
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    TimesheetEntry e, {
    required bool loading,
  }) {
    final l10n = context.l10n;
    final HoursController controller = ref.read(
      hoursControllerProvider.notifier,
    );
    AppButton button(
      String label,
      VoidCallback onPressed, [
      AppButtonVariant variant = AppButtonVariant.secondary,
    ]) => AppButton(
      label: label,
      variant: variant,
      onPressed: loading ? null : onPressed,
    );

    return <Widget>[
      if (e.own && e.status == TimesheetStatus.disputed && e.editable)
        button(
          l10n.hoursMaintain,
          () => _askReason(
            context,
            title: l10n.hoursMaintain,
            label: l10n.hoursMaintainReason,
            confirm: l10n.hoursMaintain,
            action: (String r) => controller.maintain(e, r),
          ),
        ),
      if (e.own && e.canConfirm)
        button(l10n.hoursConfirmOwn, () => controller.confirm(e)),
      if (e.canSendBack)
        button(
          e.status == TimesheetStatus.confirmed
              ? l10n.hoursReopen
              : l10n.sendBackTitle,
          () async {
            final ({SendBackKind kind, String reason})? r =
                await showSendBackSheet(context);
            if (r != null) await controller.sendBack(e, r.kind, r.reason);
          },
        ),
      if (!e.own && e.editable)
        button(
          l10n.hoursCorrectForOther,
          () => context.push(AppRoutes.correctHoursLocation(e.id)),
          AppButtonVariant.tertiary,
        ),
      if (e.editable && !e.cancelled)
        button(
          l10n.hoursCancelTitle,
          () => _askReason(
            context,
            title: l10n.hoursCancelTitle,
            label: l10n.hoursCancelReason,
            confirm: l10n.hoursCancelAction,
            destructive: true,
            action: (String r) => controller.cancel(e, r),
          ),
          AppButtonVariant.tertiary,
        ),
    ];
  }

  Widget? _mainAction(
    BuildContext context,
    WidgetRef ref,
    TimesheetEntry e, {
    required bool loading,
  }) {
    final l10n = context.l10n;
    if (e.own && e.editable) {
      return AppButton(
        label: l10n.hoursCorrectAction,
        onPressed: loading
            ? null
            : () => context.push(AppRoutes.correctHoursLocation(e.id)),
      );
    }
    if (!e.own && e.canConfirm) {
      return AppButton(
        label: l10n.teamConfirm,
        isLoading: loading,
        onPressed: () => ref.read(hoursControllerProvider.notifier).confirm(e),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(hoursControllerProvider);
    final bool loading = action.isLoading;

    return AppAsyncView<TimesheetDetails>(
      value: ref.watch(timesheetEntryProvider(entryId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(timesheetEntryProvider(entryId)),
      builder: (BuildContext context, TimesheetDetails data) {
        final TimesheetEntry e = data.entry;
        final TimesheetEvent last = data.history.last;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.hoursPath),
          title: e.own ? l10n.hoursEntryTitle : data.employeeName,
          subtitle: context.formatWeekdayDayMonth(e.date),
          bottom: _mainAction(context, ref, e, loading: loading),
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TimesheetStatusBadge.entry(e),
            ),
            if (e.needsAnswer && last.comment != null) ...<Widget>[
              AppSpacing.gapMd,
              AppBanner(
                tone: AppTone.warning,
                message: l10n.hoursSentBack(
                  last.by ?? l10n.disputeManagerDefault,
                  last.comment!,
                ),
              ),
            ],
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
                if (e.categories.isNotEmpty)
                  AppSummaryEntry(
                    label: l10n.workCategoriesTitle,
                    value: e.categories.names,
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
            for (final Widget b in _actions(
              context,
              ref,
              e,
              loading: loading,
            )) ...<Widget>[AppSpacing.gapMd, b],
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
      TimesheetEventType.maintained => l10n.hoursEventMaintained,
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
    if (h.categories.isNotEmpty) h.categories.names,
    if (h.comment != null) context.l10n.hoursQuote(h.comment!),
  ].join('\n');
}
