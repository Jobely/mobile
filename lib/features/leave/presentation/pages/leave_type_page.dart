import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Créer ou régler un type d'absence.
class LeaveTypePage extends ConsumerWidget {
  const LeaveTypePage({required this.typeId, super.key});

  /// [AppRoutes.newLeaveType] pour une création.
  final String typeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<LeaveSettings>(
        value: ref.watch(leaveSettingsProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(leaveSettingsProvider),
        builder: (BuildContext context, LeaveSettings data) => _TypeForm(
          key: ValueKey<String>(typeId),
          type: data.types
              .where((LeaveTypeRules t) => t.id == typeId)
              .firstOrNull,
        ),
      );
}

class _TypeForm extends ConsumerStatefulWidget {
  const _TypeForm({required this.type, super.key});

  final LeaveTypeRules? type;

  @override
  ConsumerState<_TypeForm> createState() => _TypeFormState();
}

class _TypeFormState extends ConsumerState<_TypeForm> {
  static const double _maxPerMonth = 31;
  static const int _noLimit = -1;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final LeaveTypeRules? _before = widget.type;
  late final TextEditingController _name = TextEditingController(
    text: _before?.name,
  );
  final TextEditingController _perMonth = TextEditingController();
  late bool _paid = _before?.isPaid ?? true;
  late bool _balance = _before?.requiresBalance ?? false;
  late bool _approval = _before?.needsApproval ?? true;
  late bool _block = _before?.blocksOverdraw ?? false;
  late bool _confidential = _before?.isConfidential ?? false;
  late bool _active = _before?.isActive ?? true;
  late int _daysBack = _before == null ? 0 : _before.maxDaysBack ?? _noLimit;
  bool _rateShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_rateShown) return;
    _rateShown = true;
    final double? rate = _before?.daysPerMonth;
    if (rate != null) _perMonth.text = context.formatDecimal(rate);
  }

  @override
  void dispose() {
    _name.dispose();
    _perMonth.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(leaveSetupControllerProvider.notifier)
        .saveType(
          _before,
          LeaveTypeRules(
            id: _before?.id,
            name: _name.text.trim(),
            isPaid: _paid,
            requiresBalance: _balance,
            needsApproval: _approval,
            blocksOverdraw: _block,
            isConfidential: _confidential,
            daysPerMonth: _balance
                ? parseDays(_perMonth.text, max: _maxPerMonth)
                : null,
            maxDaysBack: _daysBack == _noLimit ? null : _daysBack,
            isActive: _active,
          ),
        );
    if (ok && mounted) context.popOrGo(AppRoutes.leaveSettingsPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(leaveSetupControllerProvider);
    final List<int> choices = <int>{
      0,
      7,
      31,
      90,
      _daysBack,
    }.where((int d) => d != _noLimit).toList()..sort();

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.leaveSettingsPath),
      title: _before?.name ?? l10n.leaveTypeAdd,
      bottom: AppButton(
        label: l10n.commonSave,
        isLoading: action.isLoading,
        onPressed: _save,
      ),
      children: <Widget>[
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapLg,
        ],
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppTextField(
                label: l10n.leaveTypeName,
                controller: _name,
                validator: Validators.required,
              ),
              AppSpacing.gapLg,
              AppListCard(
                children: <Widget>[
                  AppToggleRow(
                    label: l10n.leaveTypeApproval,
                    hint: l10n.leaveTypeApprovalHint,
                    value: _approval,
                    onChanged: (bool v) => setState(() => _approval = v),
                  ),
                  AppToggleRow(
                    label: l10n.leaveTypePaid,
                    value: _paid,
                    onChanged: (bool v) => setState(() => _paid = v),
                  ),
                  AppToggleRow(
                    label: l10n.leaveTypeConfidential,
                    hint: l10n.leaveTypeConfidentialHint,
                    value: _confidential,
                    onChanged: (bool v) => setState(() => _confidential = v),
                  ),
                  AppToggleRow(
                    label: l10n.leaveTypeBalance,
                    value: _balance,
                    onChanged: (bool v) => setState(() => _balance = v),
                  ),
                  if (_balance)
                    AppToggleRow(
                      label: l10n.leaveTypeBlock,
                      hint: l10n.leaveTypeBlockHint,
                      value: _block,
                      onChanged: (bool v) => setState(() => _block = v),
                    ),
                  if (_before != null)
                    AppToggleRow(
                      label: l10n.leaveTypeActive,
                      hint: l10n.leaveTypeActiveHint,
                      value: _active,
                      onChanged: (bool v) => setState(() => _active = v),
                    ),
                ],
              ),
              if (_balance) ...<Widget>[
                AppSpacing.gapLg,
                AppTextField(
                  label: l10n.leaveTypePerMonth,
                  controller: _perMonth,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.days(max: _maxPerMonth),
                ),
                AppSpacing.gapSm,
                AppFootnote(l10n.leaveTypePerMonthHint),
              ],
              AppSpacing.gapLg,
              AppDropdown<int>(
                label: l10n.leaveTypeBack,
                value: _daysBack,
                items: <AppDropdownItem<int>>[
                  for (final int d in choices)
                    AppDropdownItem<int>(
                      value: d,
                      label: d == 0
                          ? l10n.leaveTypeBackNone
                          : l10n.leaveTypeBackDays(d),
                    ),
                  AppDropdownItem<int>(
                    value: _noLimit,
                    label: l10n.leaveTypeBackUnlimited,
                  ),
                ],
                onChanged: (int? v) =>
                    setState(() => _daysBack = v ?? _daysBack),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
