import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/leave_format.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_advice_view.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_status_badge.dart';

/// Une absence : dates, avertissements, historique et actions permises.
class LeaveRequestPage extends ConsumerWidget {
  const LeaveRequestPage({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(leaveControllerProvider);
    final LeaveController controller = ref.read(
      leaveControllerProvider.notifier,
    );
    final bool busy = action.isLoading;

    return AppAsyncView<LeaveDetails>(
      value: ref.watch(leaveRequestProvider(requestId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(leaveRequestProvider(requestId)),
      builder: (BuildContext context, LeaveDetails data) {
        final LeaveRequest r = data.request;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.leavePath),
          title: r.own ? context.leaveTypeName(r) : r.employeeName,
          subtitle: context.formatLeaveDates(r),
          bottom: r.canDecide
              ? Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        variant: AppButtonVariant.secondary,
                        label: l10n.leaveRefuse,
                        onPressed: busy
                            ? null
                            : () => rejectLeave(context, controller, r.id),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: AppButton(
                        label: l10n.leaveApprove,
                        isLoading: busy,
                        onPressed: () => controller.approve(r.id),
                      ),
                    ),
                  ],
                )
              : null,
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LeaveStatusBadge(request: r),
            ),
            if (r.advice != null) LeaveAdviceView(advice: r.advice!),
            AppSpacing.gapMd,
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                if (!r.own && r.typeLabel != null)
                  AppSummaryEntry(label: l10n.leaveType, value: r.typeLabel!),
                AppSummaryEntry(
                  label: l10n.leavePreviewDays,
                  value: context.formatDays(r.days),
                ),
                if (r.start != r.end && r.startHalf)
                  AppSummaryEntry(
                    label: context.formatDayMonth(r.start),
                    value: l10n.leaveFromAfternoon,
                  ),
                if (r.start != r.end && r.endHalf)
                  AppSummaryEntry(
                    label: context.formatDayMonth(r.end),
                    value: l10n.leaveUntilNoon,
                  ),
              ],
            ),
            if (!r.own && r.typeLabel == null) ...<Widget>[
              AppSpacing.gapSm,
              AppFootnote(l10n.leaveTypeHiddenHint),
            ],
            if (action.hasError && !busy) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
            ],
            if (r.canWithdraw && !r.canDecide) ...<Widget>[
              AppSpacing.gapMd,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: l10n.leaveWithdraw,
                onPressed: busy ? null : () => controller.cancel(r.id),
              ),
            ],
            if (r.canCancel) ...<Widget>[
              AppSpacing.gapMd,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: l10n.leaveCancel,
                onPressed: busy
                    ? null
                    : () async {
                        final String? reason = await AppReasonSheet.show(
                          context,
                          title: l10n.leaveCancel,
                          fieldLabel: l10n.leaveCancelReason,
                          confirmLabel: l10n.leaveCancel,
                          destructive: true,
                        );
                        if (reason != null) {
                          await controller.cancel(r.id, reason: reason);
                        }
                      },
              ),
            ],
            if (r.own &&
                r.status == LeaveStatus.approved &&
                !r.canCancel) ...<Widget>[
              AppSpacing.gapMd,
              AppFootnote(l10n.leaveCancelAsk),
            ],
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.hoursHistory),
            AppListCard(
              children: <Widget>[
                for (final LeaveEvent e in data.history.reversed)
                  AppListRow(
                    title: switch (e.type) {
                      LeaveEventType.submitted => l10n.leaveEventSubmitted,
                      LeaveEventType.declared => l10n.leaveEventDeclared,
                      LeaveEventType.recorded => l10n.leaveEventRecorded,
                      LeaveEventType.approved => l10n.leaveEventApproved,
                      LeaveEventType.rejected => l10n.leaveEventRejected,
                      LeaveEventType.withdrawn => l10n.leaveEventWithdrawn,
                      LeaveEventType.cancelled => l10n.leaveEventCancelled,
                    },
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
        );
      },
    );
  }
}

/// Un refus porte toujours un motif, lu par le collaborateur.
Future<void> rejectLeave(
  BuildContext context,
  LeaveController controller,
  String id,
) async {
  final l10n = context.l10n;
  final String? reason = await AppReasonSheet.show(
    context,
    title: l10n.leaveRefuseTitle,
    fieldLabel: l10n.leaveRefuseReason,
    confirmLabel: l10n.leaveRefuse,
    destructive: true,
  );
  if (reason != null) await controller.reject(id, reason);
}
