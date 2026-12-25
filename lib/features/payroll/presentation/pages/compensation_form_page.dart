import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/money.dart';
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
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';

/// Nouvelle rémunération, ou nouveau montant de [compensationId].
class CompensationFormPage extends ConsumerWidget {
  const CompensationFormPage({
    required this.employeeId,
    this.compensationId,
    super.key,
  });

  final String employeeId;
  final String? compensationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<MemberCompensation>(
        value: ref.watch(memberCompensationProvider(employeeId)),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(memberCompensationProvider(employeeId)),
        builder: (BuildContext _, MemberCompensation data) => _Form(
          member: data,
          changing: data.items
              .where((Compensation c) => c.id == compensationId)
              .firstOrNull,
        ),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.member, this.changing});

  final MemberCompensation member;
  final Compensation? changing;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const int _maxLabel = 80;
  static const int _maxReason = 300;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _label = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  late CompensationType _type =
      widget.changing?.type ?? CompensationType.monthly;
  late DateTime _from = _firstOfMonth();

  /// Un changement ne peut pas précéder le début de la rémunération.
  DateTime _firstOfMonth() {
    final DateTime now = DateTime.now();
    final DateTime first = DateTime(now.year, now.month);
    final DateTime? start = widget.changing?.startsOn;
    return start != null && first.isBefore(start) ? start : first;
  }

  bool get _paid => _type != CompensationType.volunteer;
  int get _decimals => AppFormatters.decimalDigits(widget.member.currency);

  @override
  void dispose() {
    _amount.dispose();
    _label.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _leave() => context.popOrGo(
    AppRoutes.memberCompensationLocation(widget.member.employeeId),
  );

  static String? _text(TextEditingController c) {
    final String v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final CompensationController controller = ref.read(
      compensationControllerProvider.notifier,
    );
    final String id = widget.member.employeeId;
    final String? amount = _paid
        ? parseAmount(_amount.text, decimals: _decimals)
        : null;
    final Compensation? changing = widget.changing;
    final bool ok = await runWithPassword(
      context,
      failure: () => controller.failure,
      action: () => changing == null
          ? controller.add(
              id,
              CompensationDraft(
                type: _type,
                effectiveFrom: _from,
                amount: amount,
                label: _text(_label),
                reason: _paid ? _text(_reason) : null,
              ),
            )
          : controller.change(
              id,
              changing.id,
              amount: amount!,
              effectiveFrom: _from,
              reason: _text(_reason),
            ),
    );
    if (ok && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(compensationControllerProvider);
    final bool enabled = !state.isLoading;
    final String currency = widget.member.currency;
    final String? amount = parseAmount(_amount.text, decimals: _decimals);
    final DateTime now = DateTime.now();
    return AppFormPage(
      onBack: _leave,
      title: widget.changing == null
          ? l10n.compensationAdd
          : l10n.compensationChange,
      subtitle: widget.member.name,
      bottom: AppButton(
        label: l10n.commonSave,
        isLoading: state.isLoading,
        onPressed: _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.changing == null) ...<Widget>[
                AppDropdown<CompensationType>(
                  label: l10n.compensationType,
                  value: _type,
                  enabled: enabled,
                  items: <AppDropdownItem<CompensationType>>[
                    for (final CompensationType t in CompensationType.values)
                      AppDropdownItem<CompensationType>(
                        value: t,
                        label: t.label(l10n),
                      ),
                  ],
                  onChanged: (CompensationType? t) =>
                      setState(() => _type = t ?? _type),
                ),
                AppSpacing.gapSm,
                AppFootnote.hint(_type.hint(l10n)),
                AppSpacing.gapLg,
              ],
              if (_paid) ...<Widget>[
                AppTextField(
                  label: l10n.compensationAmount(
                    AppFormatters.currencySymbol(currency, l10n.localeName),
                  ),
                  controller: _amount,
                  enabled: enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.compose(<Validator>[
                    Validators.required,
                    Validators.positiveAmount(decimals: _decimals),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                if (amount != null) ...<Widget>[
                  AppSpacing.gapSm,
                  // Relu avec ses espaces : un zéro de trop se voit.
                  AppFootnote.hint(
                    _type.withUnit(
                      l10n,
                      context.formatMoney(
                        Money.parse(_padded(amount, _decimals), currency),
                      ),
                    ),
                  ),
                ],
                AppSpacing.gapLg,
              ],
              AppDateField(
                label: l10n.compensationEffective,
                value: _from,
                enabled: enabled,
                firstDate: widget.changing?.startsOn ?? DateTime(2000),
                lastDate: DateTime(now.year + 5, 12, 31),
                onChanged: (DateTime d) => setState(() => _from = d),
              ),
              if (widget.changing == null) ...<Widget>[
                AppSpacing.gapLg,
                AppTextField(
                  label: l10n.compensationLabel,
                  hint: l10n.compensationLabelHint,
                  controller: _label,
                  enabled: enabled,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(_maxLabel),
                  ],
                ),
              ],
              if (_paid) ...<Widget>[
                AppSpacing.gapLg,
                AppTextField(
                  label: l10n.compensationReason,
                  controller: _reason,
                  enabled: enabled,
                  maxLines: 2,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(_maxReason),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (state.hasError && !state.isLoading) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(state.error!, l10n),
          ),
        ],
      ],
    );
  }

  /// « 12.5 » → « 12.50 » : `Money.parse` attend toutes les décimales.
  static String _padded(String amount, int decimals) {
    if (decimals == 0) return amount;
    final List<String> parts = amount.split('.');
    return '${parts.first}.'
        '${(parts.length > 1 ? parts[1] : '').padRight(decimals, '0')}';
  }
}
