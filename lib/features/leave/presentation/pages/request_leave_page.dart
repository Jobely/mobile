import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Saisir l'absence d'un collaborateur (sans téléphone, par exemple).
class RequestLeaveForPage extends ConsumerWidget {
  const RequestLeaveForPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<EmployeeFile>(
        value: ref.watch(employeeFileProvider(employeeId)),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(employeeFileProvider(employeeId)),
        builder: (BuildContext _, EmployeeFile e) =>
            RequestLeavePage(employeeId: e.id, employeeName: e.name),
      );
}

enum _DayPart { full, morning, afternoon }

/// Écran 25 · Nouvelle absence : congé, permission ou simple déclaration.
/// Jours, solde et avertissements sont calculés par le serveur.
class RequestLeavePage extends ConsumerStatefulWidget {
  const RequestLeavePage({this.employeeId, this.employeeName, super.key});

  /// Saisie pour un collaborateur : enregistrée aussitôt, motif obligatoire.
  final String? employeeId;
  final String? employeeName;

  @override
  ConsumerState<RequestLeavePage> createState() => _RequestLeavePageState();
}

class _RequestLeavePageState extends ConsumerState<RequestLeavePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _comment = TextEditingController();
  String? _typeId;
  DateTime? _start;
  DateTime? _end;
  bool _startHalf = false;
  bool _endHalf = false;

  bool get _forOther => widget.employeeId != null;
  bool get _oneDay => _start != null && _start == _end;

  LeaveRequestDraft? get _draft =>
      _typeId == null || _start == null || _end == null
      ? null
      : LeaveRequestDraft(
          typeId: _typeId!,
          start: _start!,
          end: _end!,
          startHalf: _startHalf,
          endHalf: _endHalf,
          employeeId: widget.employeeId,
        );

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  /// Les demi-journées ne veulent plus dire la même chose si les dates changent.
  void _setDates(DateTime? start, DateTime? end) => setState(() {
    _start = start;
    _end = end;
    _startHalf = false;
    _endHalf = false;
  });

  void _leave() => context.popOrGo(
    _forOther
        ? AppRoutes.memberLeaveLocation(widget.employeeId!)
        : AppRoutes.leavePath,
  );

  Future<void> _submit(LeaveRequestDraft draft) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String comment = _comment.text.trim();
    final bool ok = await ref
        .read(leaveControllerProvider.notifier)
        .submit(draft, comment: comment.isEmpty ? null : comment);
    if (ok && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(leaveControllerProvider);
    final bool loading = state.isLoading;
    final DateTime now = DateUtils.dateOnly(DateTime.now());
    final DateTime last = DateTime(now.year + 2, now.month, now.day);
    final LeaveRequestDraft? draft = _draft;
    final LeavePreview? preview = draft == null
        ? null
        : ref.watch(leavePreviewProvider(draft)).value;

    return AppAsyncView<List<LeaveType>>(
      value: ref.watch(leaveTypesProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(leaveTypesProvider),
      builder: (BuildContext _, List<LeaveType> types) => AppFormPage(
        onBack: _leave,
        title: l10n.leaveRequestTitle,
        subtitle: widget.employeeName,
        bottom: AppButton(
          label: preview?.immediate ?? _forOther
              ? l10n.leaveRecordSubmit
              : l10n.leaveRequestSubmit,
          isLoading: loading,
          onPressed: draft == null || preview == null || preview.blocked
              ? null
              : () => _submit(draft),
        ),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppDropdown<String>(
                  label: l10n.leaveType,
                  enabled: !loading,
                  value: _typeId,
                  items: <AppDropdownItem<String>>[
                    for (final LeaveType t in types)
                      AppDropdownItem<String>(value: t.id, label: t.label),
                  ],
                  onChanged: (String? id) => setState(() => _typeId = id),
                ),
                AppSpacing.gapLg,
                AppDateField(
                  label: l10n.leaveFrom,
                  value: _start,
                  enabled: !loading,
                  firstDate: DateTime(now.year - 2, now.month, now.day),
                  lastDate: last,
                  // Une absence d'un jour se saisit en un seul choix.
                  onChanged: (DateTime d) => _setDates(
                    d,
                    _end == null || _end!.isBefore(d) || _oneDay ? d : _end,
                  ),
                ),
                AppSpacing.gapLg,
                AppDateField(
                  label: l10n.leaveTo,
                  value: _end,
                  enabled: !loading,
                  firstDate: _start ?? now,
                  lastDate: last,
                  onChanged: (DateTime d) => _setDates(_start ?? d, d),
                ),
                if (_oneDay) ...<Widget>[
                  AppSpacing.gapLg,
                  AppSegmentedControl<_DayPart>(
                    segments: <AppSegment<_DayPart>>[
                      AppSegment<_DayPart>(
                        value: _DayPart.full,
                        label: l10n.leaveFullDay,
                      ),
                      AppSegment<_DayPart>(
                        value: _DayPart.morning,
                        label: toBeginningOfSentenceCase(l10n.leaveMorning),
                      ),
                      AppSegment<_DayPart>(
                        value: _DayPart.afternoon,
                        label: toBeginningOfSentenceCase(l10n.leaveAfternoon),
                      ),
                    ],
                    selected: _endHalf
                        ? _DayPart.morning
                        : (_startHalf ? _DayPart.afternoon : _DayPart.full),
                    onChanged: (_DayPart p) => setState(() {
                      _endHalf = p == _DayPart.morning;
                      _startHalf = p == _DayPart.afternoon;
                    }),
                  ),
                ] else if (_start != null && _end != null) ...<Widget>[
                  AppSpacing.gapLg,
                  AppListCard(
                    children: <Widget>[
                      AppToggleRow(
                        label: l10n.leaveStartsAfternoon,
                        value: _startHalf,
                        onChanged: (bool v) => setState(() => _startHalf = v),
                      ),
                      AppToggleRow(
                        label: l10n.leaveEndsNoon,
                        value: _endHalf,
                        onChanged: (bool v) => setState(() => _endHalf = v),
                      ),
                    ],
                  ),
                ],
                // Sous les dates : visibles avant l'envoi, même sur petit écran.
                if (preview != null) _Issues(issues: preview.issues),
                AppSpacing.gapLg,
                AppTextField(
                  label: _forOther
                      ? l10n.leaveCommentForOther
                      : l10n.leaveComment,
                  controller: _comment,
                  enabled: !loading,
                  maxLines: 2,
                  validator: _forOther ? Validators.required : null,
                ),
                if (!_forOther) ...<Widget>[
                  AppSpacing.gapSm,
                  AppFootnote(l10n.leaveCommentHint),
                ],
              ],
            ),
          ),
          if (draft != null) ...<Widget>[
            AppSpacing.gapLg,
            _Preview(draft: draft),
          ],
          if (state.hasError && !loading) ...<Widget>[
            AppSpacing.gapLg,
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(state.error!, l10n),
            ),
          ],
        ],
      ),
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.draft});

  final LeaveRequestDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref
        .watch(leavePreviewProvider(draft))
        .when(
          loading: () => const SizedBox(height: 72, child: AppLoader()),
          error: (Object e, StackTrace _) =>
              AppBanner(tone: AppTone.error, message: errorMessage(e, l10n)),
          data: (LeavePreview p) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppSummaryCard(
                entries: <AppSummaryEntry>[
                  AppSummaryEntry(
                    label: l10n.leavePreviewDays,
                    value: context.formatDays(p.days),
                  ),
                  if (p.balanceDays != null)
                    AppSummaryEntry(
                      label: l10n.homeLeaveBalance,
                      value: context.formatDays(p.balanceDays!),
                    ),
                  if (p.balanceAfterDays != null)
                    AppSummaryEntry(
                      label: l10n.leavePreviewBalanceAfter,
                      value: context.formatDays(p.balanceAfterDays!),
                    ),
                ],
              ),
              if (!p.blocked) ...<Widget>[
                AppSpacing.gapMd,
                AppFootnote(
                  p.immediate ? l10n.leaveImmediate : l10n.leaveWaits,
                ),
              ],
            ],
          ),
        );
  }
}

class _Issues extends StatelessWidget {
  const _Issues({required this.issues});

  final List<LeaveIssue> issues;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: <Widget>[
        for (final LeaveIssue i in issues) ...<Widget>[
          AppSpacing.gapMd,
          AppBanner(
            tone: i.blocking ? AppTone.error : AppTone.warning,
            message: switch (i.type) {
              LeaveIssueType.noCountedDay => l10n.leaveIssueNoDay,
              LeaveIssueType.tooOld => l10n.leaveIssueTooOld,
              LeaveIssueType.overlap => l10n.leaveIssueOverlap,
              LeaveIssueType.balanceInsufficient when i.blocking =>
                l10n.leaveIssueBalanceBlocked,
              LeaveIssueType.balanceInsufficient => l10n.leaveIssueBalance,
              LeaveIssueType.hoursDeclared => l10n.leaveIssueHours,
              LeaveIssueType.monthClosed => l10n.leaveIssueMonthClosed,
            },
          ),
        ],
      ],
    );
  }
}
