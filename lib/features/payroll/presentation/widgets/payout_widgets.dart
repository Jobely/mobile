import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/payout_sheet.dart';

/// « Noter un versement » pour une paie, ou pour toutes celles du mois.
/// Absent s'il n'y a rien à verser, ou sans le droit de le noter.
class PayoutButton extends ConsumerWidget {
  const PayoutButton({required this.month, required this.items, super.key});

  final DateTime month;
  final List<PayItem> items;

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    List<PayItem> due,
  ) async {
    final PayoutDraft? draft = await showPayoutSheet(
      context,
      month: month,
      items: due,
    );
    if (draft == null) return;
    final PayrollController c = ref.read(payrollControllerProvider.notifier);
    if (!await c.addPayouts(month, draft) && context.mounted) {
      AppFeedback.showError(context, c.failure!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final List<PayItem> due = <PayItem>[
      for (final PayItem i in items)
        if (i.canPay) i,
    ];
    if (due.isEmpty) return const SizedBox.shrink();
    return AppButton(
      variant: items.any((PayItem i) => i.canValidate)
          ? AppButtonVariant.secondary
          : AppButtonVariant.primary,
      label: due.length == 1 ? l10n.payoutAdd : l10n.payoutAddSeveral,
      isLoading: ref.watch(payrollControllerProvider).isLoading,
      onPressed: () => _add(context, ref, due),
    );
  }
}

/// Versements notés pour une paie. [onCancel] : absent de « Ma paie ».
class PayoutList extends StatelessWidget {
  const PayoutList({
    required this.payment,
    required this.payouts,
    this.onCancel,
    super.key,
  });

  final PayPayment payment;
  final List<Payout> payouts;
  final ValueChanged<Payout>? onCancel;

  static const int _maxReason = 300;

  /// Motif de l'annulation, `null` si l'on renonce.
  static Future<String?> askReason(BuildContext context) => AppReasonSheet.show(
    context,
    title: context.l10n.payoutCancelTitle,
    message: context.l10n.payoutCancelMessage,
    fieldLabel: context.l10n.payoutCancelReason,
    confirmLabel: context.l10n.payoutCancel,
    maxLength: _maxReason,
    destructive: true,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Rien à verser (total nul) et rien de noté : la section n'apprend rien.
    if (payouts.isEmpty && payment.status == PaymentStatus.paid) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: l10n.payoutsTitle),
        if (payouts.isEmpty)
          AppFootnote.hint(l10n.payoutsNone)
        else ...<Widget>[
          AppListCard(
            children: <Widget>[
              for (final Payout p in payouts)
                AppListRow(
                  title: context.formatDate(p.paidOn),
                  subtitle: p.details(context),
                  trailing: Text(
                    context.formatMoney(p.amount),
                    style: context.textStyles.titleSmall?.copyWith(
                      decoration: p.cancelled == null
                          ? null
                          : TextDecoration.lineThrough,
                      color: p.cancelled == null
                          ? null
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                  showChevron: p.canCancel && onCancel != null,
                  onTap: p.canCancel && onCancel != null
                      ? () => onCancel!(p)
                      : null,
                ),
            ],
          ),
          AppSpacing.gapSm,
          AppFootnote.hint(
            payment.status == PaymentStatus.paid
                ? l10n.payoutAllPaid
                : l10n.payoutRemaining(context.formatMoney(payment.remaining)),
          ),
        ],
        AppSpacing.gapXl,
      ],
    );
  }
}
