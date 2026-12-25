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
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';

/// Note ce que l'entreprise a versé. Une seule paie : montant libre, au plus le
/// reste ; plusieurs : le reste de chacune. `null` si l'utilisateur renonce.
Future<PayoutDraft?> showPayoutSheet(
  BuildContext context, {
  required DateTime month,
  required List<PayItem> items,
}) => showModalBottomSheet<PayoutDraft>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (BuildContext ctx) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.xl,
      0,
      AppSpacing.xl,
      AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom,
    ),
    child: _PayoutForm(month: month, items: items),
  ),
);

class _PayoutForm extends StatefulWidget {
  const _PayoutForm({required this.month, required this.items});

  final DateTime month;
  final List<PayItem> items;

  @override
  State<_PayoutForm> createState() => _PayoutFormState();
}

class _PayoutFormState extends State<_PayoutForm> {
  static const int _maxReference = 80;

  final TextEditingController _reference = TextEditingController();
  late final TextEditingController _amount = TextEditingController(
    text: AppFormatters.plainAmount(widget.items.first.payment!.remaining),
  );
  late final Set<String> _chosen = <String>{
    for (final PayItem i in widget.items) i.employeeId,
  };
  late DateTime _paidOn = _today;
  PayoutMethod? _method;

  bool get _single => widget.items.length == 1;
  Money get _remaining => widget.items.first.payment!.remaining;
  String get _currency => _remaining.currency;

  DateTime get _today {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return today.isBefore(widget.month) ? widget.month : today;
  }

  @override
  void dispose() {
    _reference.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// `null` si le montant est vide ou refusé.
  Money? get _typed {
    final int decimals = AppFormatters.decimalDigits(_currency);
    final String? amount = parseAmount(_amount.text, decimals: decimals);
    return amount == null ? null : Money.typed(amount, _currency, decimals);
  }

  List<({PayItem item, Money amount})> get _items {
    if (_single) {
      final Money? typed = _typed;
      return <({PayItem item, Money amount})>[
        if (typed != null && typed.minorUnits <= _remaining.minorUnits)
          (item: widget.items.first, amount: typed),
      ];
    }
    return <({PayItem item, Money amount})>[
      for (final PayItem i in widget.items)
        if (_chosen.contains(i.employeeId))
          (item: i, amount: i.payment!.remaining),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List<({PayItem item, Money amount})> items = _items;
    final PayoutMethod? method = _method;
    final Money total = Money(
      minorUnits: items.fold(0, (int s, i) => s + i.amount.minorUnits),
      currency: _currency,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _single ? l10n.payoutAdd : l10n.payoutAddSeveral,
          style: context.textStyles.titleLarge,
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.payoutHint),
        AppSpacing.gapLg,
        if (_single) ...<Widget>[
          AppTextField(
            label: l10n.compensationAmount(
              AppFormatters.currencySymbol(_currency, l10n.localeName),
            ),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapSm,
          AppFootnote.hint(
            (_typed?.minorUnits ?? 0) > _remaining.minorUnits
                ? l10n.payoutTooMuch(context.formatMoney(_remaining))
                : l10n.payoutRemaining(context.formatMoney(_remaining)),
          ),
        ] else ...<Widget>[
          for (final PayItem i in widget.items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(i.name),
              subtitle: Text(context.formatMoney(i.payment!.remaining)),
              value: _chosen.contains(i.employeeId),
              onChanged: (bool? v) => setState(
                () => (v ?? false)
                    ? _chosen.add(i.employeeId)
                    : _chosen.remove(i.employeeId),
              ),
            ),
          AppSpacing.gapSm,
          Text(
            l10n.payoutTotal(context.formatMoney(total)),
            style: context.textStyles.titleMedium,
          ),
        ],
        AppSpacing.gapLg,
        AppDateField(
          label: l10n.payoutDate,
          value: _paidOn,
          firstDate: widget.month,
          lastDate: _today,
          onChanged: (DateTime d) => setState(() => _paidOn = d),
        ),
        AppSpacing.gapLg,
        AppDropdown<PayoutMethod>(
          label: l10n.payoutMethod,
          hint: l10n.payoutMethodHint,
          value: method,
          items: <AppDropdownItem<PayoutMethod>>[
            for (final PayoutMethod m in PayoutMethod.values)
              AppDropdownItem<PayoutMethod>(value: m, label: m.label(l10n)),
          ],
          onChanged: (PayoutMethod? m) => setState(() => _method = m),
        ),
        AppSpacing.gapLg,
        AppTextField(
          label: l10n.payoutReference,
          controller: _reference,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(_maxReference),
          ],
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.payoutVisible),
        AppSpacing.gapLg,
        AppButton(
          label: l10n.payoutConfirm,
          onPressed: items.isEmpty || method == null
              ? null
              : () {
                  final String reference = _reference.text.trim();
                  Navigator.of(context).pop(
                    PayoutDraft(
                      items: items,
                      paidOn: _paidOn,
                      method: method,
                      reference: reference.isEmpty ? null : reference,
                    ),
                  );
                },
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
