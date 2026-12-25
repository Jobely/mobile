import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';

/// `input` à `null` : revenir à la valeur proposée, ou retirer la ligne.
typedef PayLineChoice = ({PayLineInput? input});

typedef PayExtraDraft = ({PayLineKind kind, String label, String amount});

/// `null` si l'utilisateur renonce.
Future<PayLineChoice?> showPayLineSheet(BuildContext context, PayLine line) =>
    _show<PayLineChoice>(context, _LineForm(line: line));

Future<PayExtraDraft?> showPayExtraSheet(
  BuildContext context,
  String currency,
) => _show<PayExtraDraft>(context, _ExtraForm(currency: currency));

Future<T?> _show<T>(BuildContext context, Widget form) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: form,
      ),
    );

const TextInputType _decimal = TextInputType.numberWithOptions(decimal: true);

class _LineForm extends StatefulWidget {
  const _LineForm({required this.line});

  final PayLine line;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  static const int _maxReason = 300;
  static const double _maxQuantity = 999;
  static const int _maxHours = 744; // un mois de 31 jours

  final TextEditingController _value = TextEditingController();
  final TextEditingController _minutes = TextEditingController();
  late final TextEditingController _reason = TextEditingController(
    text: widget.line.reason,
  );

  PayLine get _line => widget.line;
  String get _currency => (_line.amount ?? _line.rate)!.currency;
  int get _decimals => AppFormatters.decimalDigits(_currency);

  @override
  void dispose() {
    _value.dispose();
    _minutes.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// `null` tant que la saisie est incomplète ou refusée.
  PayLineInput? get _input {
    final String reason = _reason.text.trim();
    final String? why = reason.isEmpty ? null : reason;
    switch (_line.editable) {
      case PayLineField.amount:
        final String? amount = parseAmount(
          _value.text,
          decimals: _decimals,
          allowZero: true,
        );
        return amount == null
            ? null
            : PayLineInput(amount: amount, reason: why);
      case PayLineField.quantity:
        final double? quantity = parseDays(
          _value.text,
          max: _maxQuantity,
          allowZero: true,
        );
        return quantity == null
            ? null
            : PayLineInput(
                quantity: _value.text.trim().replaceAll(',', '.'),
                reason: why,
              );
      case PayLineField.minutes:
        final int? hours = _whole(_value.text, _maxHours);
        final int? minutes = _whole(_minutes.text, 59);
        final bool empty =
            _value.text.trim().isEmpty && _minutes.text.trim().isEmpty;
        return hours == null || minutes == null || empty
            ? null
            : PayLineInput(minutes: hours * 60 + minutes, reason: why);
      case PayLineField.dismiss:
        return PayLineInput(amount: '0', reason: why);
      case PayLineField.remove:
      case null:
        return null;
    }
  }

  static int? _whole(String text, int max) {
    final int? v = text.trim().isEmpty ? 0 : int.tryParse(text.trim());
    return v == null || v < 0 || v > max ? null : v;
  }

  void _done(PayLineInput? input) => Navigator.of(context).pop((input: input));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final PayLineField? field = _line.editable;
    final PayLineInput? input = _input;
    final bool removable = field == PayLineField.remove;
    final bool dismissable = field == PayLineField.dismiss;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(_line.title(context), style: context.textStyles.titleLarge),
        for (final String d in _line.details(context)) AppFootnote.hint(d),
        if (_line.amount != null)
          AppFootnote.hint(
            l10n.payLineCurrent(context.formatMoney(_line.amount!)),
          ),
        AppSpacing.gapLg,
        if (field == PayLineField.amount) ...<Widget>[
          AppTextField(
            label: l10n.compensationAmount(
              AppFormatters.currencySymbol(_currency, l10n.localeName),
            ),
            controller: _value,
            keyboardType: _decimal,
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapSm,
          AppFootnote.hint(
            input != null
                ? context.formatMoney(
                    Money.typed(input.amount!, _currency, _decimals),
                  )
                : _line.kind == PayLineKind.unpaidAbsence ||
                      _line.kind == PayLineKind.contribution
                ? l10n.payLineAbsenceHint
                : _line.kind == PayLineKind.employerContribution
                ? l10n.payLineEmployerHint
                : _line.agreed != null
                ? l10n.payLineFixedHint
                : l10n.payLineZeroHint,
          ),
        ],
        if (field == PayLineField.quantity)
          AppTextField(
            label: _line.type == CompensationType.mission
                ? l10n.payLineMissions
                : l10n.payLineDays,
            controller: _value,
            keyboardType: _decimal,
            onChanged: (_) => setState(() {}),
          ),
        if (field == PayLineField.minutes)
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: l10n.payLineHours,
                  controller: _value,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: AppTextField(
                  label: l10n.payLineMinutes,
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        if (dismissable)
          AppFootnote.hint(
            _line.overridden
                ? l10n.payAdjustmentDismissed
                : l10n.payAdjustmentHint,
          ),
        if (!removable && !(dismissable && _line.overridden)) ...<Widget>[
          AppSpacing.gapLg,
          AppTextField(
            label: l10n.compensationReason,
            controller: _reason,
            maxLines: 2,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(_maxReason),
            ],
          ),
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.payReasonHint),
          AppSpacing.gapLg,
          AppButton(
            label: dismissable ? l10n.payAdjustmentDismiss : l10n.commonSave,
            onPressed: input == null ? null : () => _done(_input),
          ),
        ],
        if (removable)
          AppButton(
            variant: AppButtonVariant.destructive,
            label: l10n.payLineRemove,
            onPressed: () => _done(null),
          ),
        if (_line.overridden && !removable) ...<Widget>[
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: dismissable
                ? l10n.payAdjustmentRestore
                : _line.proposed == null
                ? l10n.payLineErase
                : l10n.payLineReset(context.formatMoney(_line.proposed!)),
            onPressed: () => _done(null),
          ),
        ],
        AppSpacing.gapSm,
        AppButton(
          variant: AppButtonVariant.tertiary,
          label: l10n.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _ExtraForm extends StatefulWidget {
  const _ExtraForm({required this.currency});

  final String currency;

  @override
  State<_ExtraForm> createState() => _ExtraFormState();
}

class _ExtraFormState extends State<_ExtraForm> {
  static const int _maxLabel = 80;

  final TextEditingController _label = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  PayLineKind _kind = PayLineKind.bonus;

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int decimals = AppFormatters.decimalDigits(widget.currency);
    final String label = _label.text.trim();
    final String? amount = parseAmount(_amount.text, decimals: decimals);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.payExtraAdd, style: context.textStyles.titleLarge),
        AppSpacing.gapLg,
        AppDropdown<PayLineKind>(
          label: l10n.payExtraKind,
          value: _kind,
          items: <AppDropdownItem<PayLineKind>>[
            for (final PayLineKind k in PayLineKind.extras)
              AppDropdownItem<PayLineKind>(value: k, label: k.label(l10n)),
          ],
          onChanged: (PayLineKind? k) => setState(() => _kind = k ?? _kind),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(_kind.hint(l10n)),
        AppSpacing.gapLg,
        AppTextField(
          label: l10n.payExtraLabel,
          hint: l10n.payExtraLabelHint,
          controller: _label,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(_maxLabel),
          ],
          onChanged: (_) => setState(() {}),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.payExtraVisible),
        AppSpacing.gapLg,
        AppTextField(
          label: l10n.compensationAmount(
            AppFormatters.currencySymbol(widget.currency, l10n.localeName),
          ),
          controller: _amount,
          keyboardType: _decimal,
          onChanged: (_) => setState(() {}),
        ),
        if (amount != null) ...<Widget>[
          AppSpacing.gapSm,
          AppFootnote.hint(
            context.formatMoney(Money.typed(amount, widget.currency, decimals)),
          ),
        ],
        AppSpacing.gapLg,
        AppButton(
          label: l10n.payExtraConfirm,
          onPressed: label.isEmpty || amount == null
              ? null
              : () =>
                    Navigator.of(context)
                        .pop((kind: _kind, label: label, amount: amount)),
        ),
        AppSpacing.gapSm,
        AppButton(
          variant: AppButtonVariant.tertiary,
          label: l10n.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
