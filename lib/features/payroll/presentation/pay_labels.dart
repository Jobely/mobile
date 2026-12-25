import 'package:flutter/widgets.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';

extension PayLineKindLabels on PayLineKind {
  String label(AppLocalizations l10n) => switch (this) {
    PayLineKind.compensation => l10n.employeeCompensation,
    PayLineKind.unpaidAbsence => l10n.payLineAbsence,
    PayLineKind.overtime => l10n.payLineOvertime,
    PayLineKind.adjustment => l10n.payLineAdjustment,
    PayLineKind.contribution => l10n.payLineContribution,
    PayLineKind.employerContribution => l10n.payLineContribution,
    PayLineKind.bonus => l10n.payExtraBonus,
    PayLineKind.reimbursement => l10n.payExtraReimbursement,
    PayLineKind.advance => l10n.payExtraAdvance,
    PayLineKind.deduction => l10n.payExtraDeduction,
  };

  /// Effet sur le total, pour ne pas se tromper de sens.
  String hint(AppLocalizations l10n) => switch (this) {
    PayLineKind.advance => l10n.payExtraAdvanceHint,
    PayLineKind.deduction => l10n.payExtraDeductionHint,
    PayLineKind.reimbursement => l10n.payExtraReimbursementHint,
    _ => l10n.payExtraBonusHint,
  };
}

extension PayLineLabels on PayLine {
  String title(BuildContext context) {
    final l10n = context.l10n;
    if (label != null) return label!;
    if (month != null) {
      return l10n.payLineAdjustmentOf(context.formatMonthYear(month!));
    }
    return type != null && kind == PayLineKind.compensation
        ? type!.label(l10n)
        : kind.label(l10n);
  }

  /// D'où vient le montant : heures, jours, prorata, forfait.
  List<String> details(BuildContext context) {
    final l10n = context.l10n;
    String money(Money m) => context.formatMoney(m);
    final String? unit = rate == null || type == null
        ? null
        : type!.withUnit(l10n, money(rate!));
    return <String>[
      if (label != null)
        kind == PayLineKind.compensation && type != null
            ? type!.label(l10n)
            : kind.label(l10n),
      if (minutes != null)
        <String>[
          context.formatDuration(minutes!),
          ?unit,
          if (percent != null)
            l10n.payPercentMore(context.formatDecimal(percent!)),
        ].join(' · ')
      else if (quantity != null)
        <String>[
          type == CompensationType.mission
              ? l10n.payMissions(context.formatDecimal(quantity!))
              : context.formatDays(quantity!),
          ?unit,
        ].join(' · ')
      else if (days != null && ofDays != null)
        kind == PayLineKind.unpaidAbsence
            ? l10n.payAbsenceDays(
                context.formatDays(days!),
                context.formatDecimal(ofDays!),
              )
            : l10n.payProrata(
                context.formatDecimal(days!),
                context.formatDecimal(ofDays!),
                money(rate!),
              )
      else if (type != null && type != CompensationType.monthly)
        ?unit,
      if (base != null && percent != null)
        l10n.payPercentOf(context.formatDecimal(percent!), money(base!)),
      if (employee != null && employee!.minorUnits != 0)
        l10n.payAdjustmentEmployee(money(employee!)),
      if (employer != null && employer!.minorUnits != 0)
        l10n.payAdjustmentEmployer(money(employer!)),
      if (agreed != null)
        l10n.payFixedProgress(money(agreed!), money(alreadyPaid!)),
    ];
  }
}

extension PayAlertLabels on PayAlert {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (kind) {
      PayAlertKind.quantityMissing => l10n.payAlertQuantity,
      PayAlertKind.severalHourly => l10n.payAlertSeveralHourly,
      PayAlertKind.noHours => l10n.payAlertNoHours,
      PayAlertKind.hoursPending => l10n.payAlertHoursPending(count),
      PayAlertKind.leavePending => l10n.payAlertLeavePending(count),
      PayAlertKind.overtime => l10n.payAlertOvertime(
        context.formatDuration(count),
      ),
      PayAlertKind.fixedExceeded => l10n.payAlertFixedExceeded,
      PayAlertKind.negativeTotal => l10n.payAlertNegative,
      PayAlertKind.changedSince => l10n.payAlertChangedSince,
    };
  }
}

extension PayoutMethodLabels on PayoutMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PayoutMethod.cash => l10n.payoutCash,
    PayoutMethod.bankTransfer => l10n.payoutBankTransfer,
    PayoutMethod.mobileMoney => l10n.payoutMobileMoney,
    PayoutMethod.cheque => l10n.payoutCheque,
    PayoutMethod.other => l10n.payoutOther,
  };
}

extension PayoutLabels on Payout {
  /// Moyen et référence, puis qui l'a noté ou annulé (côté entreprise).
  String details(BuildContext context) {
    final l10n = context.l10n;
    return <String>[
      <String>[method.label(l10n), ?reference].join(' · '),
      if (cancelled case final c?) ...<String>[
        l10n.payoutCancelledBy(c.by ?? '—', context.formatDate(c.at)),
        l10n.hoursQuote(c.reason),
      ] else if (at != null)
        l10n.payoutBy(by ?? '—', context.formatDate(at!)),
    ].join('\n');
  }
}

extension PaymentStatusLabels on PaymentStatus {
  (String, AppTone) badge(AppLocalizations l10n) => switch (this) {
    PaymentStatus.pending => (l10n.payStatusToPay, AppTone.info),
    PaymentStatus.partial => (l10n.payStatusPartial, AppTone.warning),
    PaymentStatus.paid => (l10n.payStatusPaid, AppTone.success),
  };
}

class PayStatusBadge extends StatelessWidget {
  const PayStatusBadge(this.item, {super.key});

  final PayItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, AppTone tone) = switch (item.status) {
      PayStatus.validated =>
        item.payment?.status.badge(l10n) ??
            (l10n.payStatusValidated, AppTone.success),
      _ when item.blocked => (l10n.payStatusIncomplete, AppTone.warning),
      PayStatus.prepared when item.outdated => (
        l10n.payStatusOutdated,
        AppTone.warning,
      ),
      PayStatus.prepared => (l10n.payStatusReady, AppTone.info),
      PayStatus.open => (l10n.payStatusOpen, AppTone.neutral),
    };
    return AppBadge(label: label, tone: tone);
  }
}
