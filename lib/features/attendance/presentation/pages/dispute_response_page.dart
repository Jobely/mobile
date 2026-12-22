import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';

/// Écran 24 · Répondre à une contestation (la déclaration d'origine est conservée).
class DisputeResponsePage extends ConsumerStatefulWidget {
  const DisputeResponsePage({required this.entryId, super.key});

  final String entryId;

  @override
  ConsumerState<DisputeResponsePage> createState() =>
      _DisputeResponsePageState();
}

class _DisputeResponsePageState extends ConsumerState<DisputeResponsePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _response = TextEditingController();
  bool _correcting = false;
  TimeOfDay? _start;
  TimeOfDay? _end;

  @override
  void dispose() {
    _response.dispose();
    super.dispose();
  }

  TimeOfDay _tod(LocalTime t) => TimeOfDay(hour: t.hour, minute: t.minute);

  Future<void> _submit(TimesheetEntry entry) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TimesheetDraft? correction;
    if (_correcting) {
      final TimeOfDay s = _start ?? _tod(entry.start);
      final TimeOfDay e = _end ?? _tod(entry.end);
      correction = TimesheetDraft(
        date: entry.date,
        start: LocalTime(s.hour, s.minute),
        end: LocalTime(e.hour, e.minute),
        breakMinutes: entry.breakMinutes,
      );
      if (correction.validate().isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hoursErrorEndBeforeStart)),
        );
        return;
      }
    }
    final bool ok = await ref
        .read(respondDisputeControllerProvider.notifier)
        .submit(
          entryId: widget.entryId,
          response: _response.text.trim(),
          correction: correction,
        );
    if (ok && mounted) context.go(AppRoutes.hoursPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<DisputeDetails> dispute = ref.watch(
      disputeProvider(widget.entryId),
    );
    final AsyncValue<void> state = ref.watch(respondDisputeControllerProvider);
    final bool loading = state.isLoading;

    return AppAsyncView<DisputeDetails>(
      value: dispute,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(disputeProvider(widget.entryId)),
      builder: (BuildContext _, DisputeDetails data) {
        final TimesheetEntry e = data.entry;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.hoursPath),
          title: l10n.disputeTitle,
          subtitle: context.formatWeekdayDayMonth(e.date),
          bottom: AppButton(
            label: l10n.disputeSend,
            isLoading: loading,
            onPressed: () => _submit(e),
          ),
          children: <Widget>[
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                AppSummaryEntry(
                  label: l10n.disputeOriginal,
                  value:
                      '${context.formatTime(_tod(e.start))} – ${context.formatTime(_tod(e.end))}',
                ),
                AppSummaryEntry(
                  label: l10n.declareBreak,
                  value: context.formatDuration(e.breakMinutes),
                ),
                AppSummaryEntry(
                  label: l10n.summaryAmountDuration,
                  value: context.formatDuration(e.durationMinutes),
                ),
              ],
            ),
            AppSpacing.gapLg,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.disputeManagerComment(
                      data.managerRoleLabel ?? l10n.disputeManagerDefault,
                    ),
                    style: context.textStyles.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  AppSpacing.gapXs,
                  Text(
                    data.managerComment,
                    style: context.textStyles.bodyMedium,
                  ),
                  AppSpacing.gapXs,
                  Text(
                    context.formatDate(data.commentedAt),
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            Form(
              key: _formKey,
              child: AppTextField(
                label: l10n.disputeYourResponse,
                controller: _response,
                enabled: !loading,
                maxLines: 4,
                validator: Validators.required,
              ),
            ),
            AppSpacing.gapMd,
            AppButton(
              variant: AppButtonVariant.secondary,
              label: _correcting
                  ? l10n.disputeCancelCorrection
                  : l10n.disputeProposeCorrection,
              onPressed: loading
                  ? null
                  : () => setState(() => _correcting = !_correcting),
            ),
            if (_correcting) ...<Widget>[
              AppSpacing.gapLg,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareStart,
                      value: _start ?? _tod(e.start),
                      onChanged: (TimeOfDay t) => setState(() => _start = t),
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareEnd,
                      value: _end ?? _tod(e.end),
                      onChanged: (TimeOfDay t) => setState(() => _end = t),
                    ),
                  ),
                ],
              ),
            ],
            if (state.hasError && !loading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(state.error!, l10n),
              ),
            ],
          ],
        );
      },
    );
  }
}
