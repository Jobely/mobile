import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';

/// Écrans 22 et 46 · Déclarer des heures (avec erreurs de validation).
class DeclareHoursPage extends ConsumerStatefulWidget {
  const DeclareHoursPage({super.key});

  @override
  ConsumerState<DeclareHoursPage> createState() => _DeclareHoursPageState();
}

class _DeclareHoursPageState extends ConsumerState<DeclareHoursPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _break = TextEditingController();
  final TextEditingController _project = TextEditingController();
  final TextEditingController _comment = TextEditingController();
  DateTime _date = DateTime.now();
  TimeOfDay? _start;
  TimeOfDay? _end;
  List<TimesheetIssue> _issues = const <TimesheetIssue>[];

  @override
  void dispose() {
    _break.dispose();
    _project.dispose();
    _comment.dispose();
    super.dispose();
  }

  LocalTime _local(TimeOfDay t) => LocalTime(t.hour, t.minute);

  TimesheetDraft? _draft() {
    if (_start == null || _end == null) return null;
    return TimesheetDraft(
      date: _date,
      start: _local(_start!),
      end: _local(_end!),
      breakMinutes: int.tryParse(_break.text.trim()) ?? 0,
      project: _project.text.trim().isEmpty ? null : _project.text.trim(),
      comment: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool formOk = _formKey.currentState?.validate() ?? false;
    final TimesheetDraft? draft = _draft();
    final List<TimesheetIssue> issues =
        draft?.validate() ?? const <TimesheetIssue>[];
    setState(() => _issues = issues);
    if (!formOk || draft == null || issues.isNotEmpty) return;
    final bool ok = await ref
        .read(submitTimesheetControllerProvider.notifier)
        .submit(draft);
    if (ok && mounted) context.go(AppRoutes.hoursPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(submitTimesheetControllerProvider);
    final bool loading = state.isLoading;
    final TimesheetDraft? preview = _draft();
    final DateTime now = DateTime.now();

    final String? endError = _issues.contains(TimesheetIssue.endBeforeStart)
        ? l10n.hoursErrorEndBeforeStart
        : null;
    final String? breakError = _issues.contains(TimesheetIssue.breakTooLong)
        ? l10n.hoursErrorBreakTooLong
        : null;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.hoursPath),
      title: l10n.declareTitle,
      bottom: AppButton(
        label: l10n.declareSubmit,
        isLoading: loading,
        onPressed: _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppDateField(
                label: l10n.declareDate,
                value: _date,
                enabled: !loading,
                firstDate: now.subtract(const Duration(days: 90)),
                lastDate: now,
                onChanged: (DateTime d) => setState(() => _date = d),
              ),
              AppSpacing.gapLg,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareStart,
                      value: _start,
                      enabled: !loading,
                      onChanged: (TimeOfDay t) => setState(() {
                        _start = t;
                        _issues = const <TimesheetIssue>[];
                      }),
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareEnd,
                      value: _end,
                      enabled: !loading,
                      errorText: endError,
                      onChanged: (TimeOfDay t) => setState(() {
                        _end = t;
                        _issues = const <TimesheetIssue>[];
                      }),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapLg,
              AppTextField(
                label: l10n.declareBreak,
                controller: _break,
                enabled: !loading,
                hint: '30',
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l10n.declareMinutesUnit),
                ),
                validator: (_) => null,
                onChanged: (_) =>
                    setState(() => _issues = const <TimesheetIssue>[]),
              ),
              if (breakError != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    breakError,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              AppSpacing.gapLg,
              AppTextField(
                label: l10n.declareProject,
                controller: _project,
                enabled: !loading,
                textInputAction: TextInputAction.next,
              ),
              AppSpacing.gapLg,
              AppTextField(
                label: l10n.declareComment,
                controller: _comment,
                enabled: !loading,
                maxLines: 3,
              ),
            ],
          ),
        ),
        if (preview != null && preview.validate().isEmpty) ...<Widget>[
          AppSpacing.gapLg,
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(
                label: l10n.declareEstimatedDuration,
                value: context.formatDuration(preview.estimatedMinutes),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            l10n.declareServerNote,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
        if (_issues.isNotEmpty) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: l10n.declareFixErrors),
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
  }
}
