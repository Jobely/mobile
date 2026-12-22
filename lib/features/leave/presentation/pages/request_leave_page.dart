import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_requirement_item.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Écran 25 · Demander un congé. Jours, solde et circuit de validation
/// sont calculés par le serveur (règles du pays et de l'entreprise).
class RequestLeavePage extends ConsumerStatefulWidget {
  const RequestLeavePage({super.key});

  @override
  ConsumerState<RequestLeavePage> createState() => _RequestLeavePageState();
}

class _RequestLeavePageState extends ConsumerState<RequestLeavePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _typeId;
  DateTime? _start;
  DateTime? _end;

  bool get _rangeValid =>
      _start != null && _end != null && !_end!.isBefore(_start!);

  LeaveRequestDraft? get _draft => (_typeId != null && _rangeValid)
      ? LeaveRequestDraft(typeId: _typeId!, start: _start!, end: _end!)
      : null;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final LeaveRequestDraft? draft = _draft;
    if (!(_formKey.currentState?.validate() ?? false) || draft == null) {
      setState(() {});
      return;
    }
    final bool ok = await ref
        .read(submitLeaveControllerProvider.notifier)
        .submit(draft);
    if (ok && mounted) context.go(AppRoutes.leavePath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<List<LeaveType>> types = ref.watch(leaveTypesProvider);
    final AsyncValue<void> state = ref.watch(submitLeaveControllerProvider);
    final bool loading = state.isLoading;
    final DateTime now = DateTime.now();
    final LeaveRequestDraft? draft = _draft;

    return AppAsyncView<List<LeaveType>>(
      value: types,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(leaveTypesProvider),
      builder: (BuildContext _, List<LeaveType> data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.leavePath),
        title: l10n.leaveRequestTitle,
        bottom: AppButton(
          label: l10n.leaveRequestSubmit,
          isLoading: loading,
          onPressed: _submit,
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
                    for (final LeaveType t in data)
                      AppDropdownItem<String>(value: t.id, label: t.label),
                  ],
                  onChanged: (String? id) => setState(() => _typeId = id),
                ),
                AppSpacing.gapLg,
                AppDateField(
                  label: l10n.leaveFrom,
                  value: _start,
                  enabled: !loading,
                  firstDate: now.subtract(const Duration(days: 30)),
                  lastDate: now.add(const Duration(days: 730)),
                  onChanged: (DateTime d) => setState(() {
                    _start = d;
                    if (_end != null && _end!.isBefore(d)) _end = d;
                  }),
                ),
                AppSpacing.gapLg,
                AppDateField(
                  label: l10n.leaveTo,
                  value: _end,
                  enabled: !loading,
                  firstDate: _start ?? now.subtract(const Duration(days: 30)),
                  lastDate: now.add(const Duration(days: 730)),
                  onChanged: (DateTime d) => setState(() => _end = d),
                ),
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
    final AsyncValue<LeavePreview> preview = ref.watch(
      leavePreviewProvider(draft),
    );
    return preview.when(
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
                value: l10n.daysCount(p.days),
              ),
              AppSummaryEntry(
                label: l10n.leavePreviewBalanceAfter,
                value: l10n.daysCount(p.balanceAfterDays),
              ),
            ],
          ),
          AppSpacing.gapLg,
          Text(l10n.leaveApprovalChain, style: context.textStyles.titleMedium),
          AppSpacing.gapSm,
          AppCard(
            child: Column(
              children: <Widget>[
                for (final ApprovalStep step in p.chain)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: AppRequirementItem(
                      label: step.label,
                      isMet: step.status == ApprovalStepStatus.approved,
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
