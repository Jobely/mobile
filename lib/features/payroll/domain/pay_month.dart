import 'package:jobely/core/domain/money.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';

/// `prepared` : signalée prête ; `validated` : figée, ne change plus.
enum PayStatus { open, prepared, validated }

enum PayLineKind {
  compensation('compensation'),
  unpaidAbsence('unpaid_absence'),
  overtime('overtime'),
  adjustment('adjustment'),
  contribution('contribution'),

  /// Part de l'entreprise : jamais dans le total à payer.
  employerContribution('employer_contribution'),
  bonus('bonus'),
  reimbursement('reimbursement'),
  advance('advance'),
  deduction('deduction');

  const PayLineKind(this.code);

  final String code;

  static PayLineKind parse(String code) =>
      values.firstWhere((PayLineKind k) => k.code == code);

  /// Lignes ajoutées à la main.
  static const List<PayLineKind> extras = <PayLineKind>[
    bonus,
    reimbursement,
    advance,
    deduction,
  ];
}

/// Ce qui peut être saisi sur une ligne.
enum PayLineField { amount, quantity, minutes, dismiss, remove }

enum PayAlertKind {
  quantityMissing('quantity_missing', blocking: true),
  severalHourly('several_hourly'),
  noHours('no_hours'),
  hoursPending('hours_pending'),
  leavePending('leave_pending'),
  overtime('overtime'),
  fixedExceeded('fixed_exceeded'),
  negativeTotal('negative_total', blocking: true),
  changedSince('changed_since');

  const PayAlertKind(this.code, {this.blocking = false});

  final String code;
  final bool blocking;

  static PayAlertKind? tryParse(String code) =>
      values.where((PayAlertKind k) => k.code == code).firstOrNull;
}

class PayAlert {
  const PayAlert(this.kind, [this.count = 0]);

  final PayAlertKind kind;

  /// Nombre de déclarations ou de demandes ; minutes pour [PayAlertKind.overtime].
  final int count;
}

class PayLine {
  const PayLine({
    required this.key,
    required this.kind,
    this.amount,
    this.type,
    this.label,
    this.proposed,
    this.overridden = false,
    this.editable,
    this.rate,
    this.minutes,
    this.quantity,
    this.days,
    this.ofDays,
    this.percent,
    this.base,
    this.employee,
    this.employer,
    this.month,
    this.agreed,
    this.alreadyPaid,
    this.reason,
  });

  final String key;
  final PayLineKind kind;
  final CompensationType? type;
  final String? label;

  /// Négatif pour une déduction ; `null` : une quantité reste à saisir.
  final Money? amount;

  /// Valeur calculée par Jobely ; l'entreprise peut la remplacer.
  final Money? proposed;
  final bool overridden;
  final PayLineField? editable;
  final Money? rate;
  final int? minutes;
  final double? quantity;
  final double? days;
  final double? ofDays;
  final double? percent;

  /// Cotisation en pourcentage : montant sur lequel elle est calculée.
  final Money? base;

  /// Régularisation : cotisations comprises, et part de l'entreprise, à part.
  final Money? employee;
  final Money? employer;

  /// Mois corrigé par une régularisation.
  final DateTime? month;

  /// Forfait : total convenu, et part déjà validée sur d'autres mois.
  final Money? agreed;
  final Money? alreadyPaid;
  final String? reason;
}

enum PaymentStatus { pending, partial, paid }

enum PayoutMethod {
  cash('cash'),
  bankTransfer('bank_transfer'),
  mobileMoney('mobile_money'),
  cheque('cheque'),
  other('other');

  const PayoutMethod(this.code);

  final String code;

  static PayoutMethod parse(String code) =>
      values.firstWhere((PayoutMethod m) => m.code == code);
}

/// Où en est le règlement d'une paie validée, d'après les versements notés.
class PayPayment {
  const PayPayment({
    required this.status,
    required this.paid,
    required this.remaining,
  });

  final PaymentStatus status;
  final Money paid;
  final Money remaining;
}

/// Somme déjà versée par l'entreprise, notée après coup.
class Payout {
  const Payout({
    required this.paidOn,
    required this.amount,
    required this.method,
    this.id,
    this.reference,
    this.by,
    this.at,
    this.cancelled,
    this.canCancel = false,
  });

  /// `null` dans sa propre paie, simplement consultée.
  final String? id;
  final DateTime paidOn;
  final Money amount;
  final PayoutMethod method;
  final String? reference;
  final String? by;
  final DateTime? at;

  /// Un versement annulé reste visible, mais ne compte plus.
  final ({String reason, String? by, DateTime at})? cancelled;
  final bool canCancel;
}

/// Versement à noter : une ou plusieurs paies, même date et même moyen.
class PayoutDraft {
  const PayoutDraft({
    required this.items,
    required this.paidOn,
    required this.method,
    this.reference,
  });

  final List<({PayItem item, Money amount})> items;
  final DateTime paidOn;
  final PayoutMethod method;
  final String? reference;
}

/// Contenu de l'export comptable.
enum PayExport { pays, payouts }

/// Une personne dans la paie du mois.
class PayItem {
  const PayItem({
    required this.employeeId,
    required this.name,
    required this.status,
    required this.total,
    required this.alerts,
    required this.version,
    required this.canValidate,
    this.outdated = false,
    this.payment,
    this.canPay = false,
  });

  final String employeeId;
  final String name;
  final PayStatus status;
  final Money total;
  final List<PayAlert> alerts;

  /// Empreinte de ce qui est affiché : le serveur refuse si cela a changé.
  final String version;
  final bool canValidate;

  /// Préparée, mais une donnée a changé depuis.
  final bool outdated;

  /// `null` tant que la paie n'est pas validée.
  final PayPayment? payment;

  /// Un versement peut être noté par l'utilisateur.
  final bool canPay;

  bool get blocked => alerts.any((PayAlert a) => a.kind.blocking);
  bool get canPrepare =>
      !blocked &&
      (status == PayStatus.open || (status == PayStatus.prepared && outdated));
}

/// Ce que l'entreprise doit reverser pour une cotisation, sur tout le mois.
class ContributionTotal {
  const ContributionTotal({
    required this.employee,
    required this.employer,
    this.name,
  });

  /// `null` : régularisations de mois précédents.
  final String? name;
  final Money employee;
  final Money employer;

  Money get total => Money(
    minorUnits: employee.minorUnits + employer.minorUnits,
    currency: employee.currency,
  );
}

class PayMonth {
  const PayMonth({
    required this.month,
    required this.total,
    required this.items,
    required this.others,
    this.contributions = const <ContributionTotal>[],
    this.monthNotEnded = false,
    this.hoursNotClosed = false,
    this.fourEyes = false,
    this.paid,
    this.remaining,
  });

  final DateTime month;
  final Money total;
  final List<PayItem> items;

  /// Sans rien à payer ce mois-ci.
  final List<({String id, String name})> others;
  final List<ContributionTotal> contributions;
  final bool monthNotEnded;
  final bool hoursNotClosed;
  final bool fourEyes;

  /// Versé et reste à verser, sur les paies validées.
  final Money? paid;
  final Money? remaining;
}

class PaySheet {
  const PaySheet({
    required this.item,
    required this.month,
    required this.canEdit,
    required this.lines,
    this.payouts = const <Payout>[],
    this.employerTotal,
    this.gap,
    this.preparedBy,
    this.preparedAt,
    this.validatedBy,
    this.validatedAt,
  });

  final PayItem item;
  final DateTime month;
  final bool canEdit;
  final List<PayLine> lines;
  final List<Payout> payouts;

  /// À la charge de l'entreprise, en plus du total ; `null` : rien.
  final Money? employerTotal;

  /// Écart apparu après la validation, proposé sur un mois suivant.
  final Money? gap;
  final String? preparedBy;
  final DateTime? preparedAt;
  final String? validatedBy;
  final DateTime? validatedAt;

  String get currency => item.total.currency;
}

/// Saisie d'une ligne : une seule valeur, selon [PayLineField].
class PayLineInput {
  const PayLineInput({this.amount, this.quantity, this.minutes, this.reason});

  final String? amount;
  final String? quantity;
  final int? minutes;
  final String? reason;
}

/// Sa propre paie. [validatedAt] à `null` : estimation.
class OwnPay {
  const OwnPay({
    required this.month,
    required this.total,
    this.validatedAt,
    this.payment,
    this.payouts = const <Payout>[],
    this.lines = const <PayLine>[],
  });

  final DateTime month;
  final Money total;
  final DateTime? validatedAt;
  final PayPayment? payment;
  final List<Payout> payouts;
  final List<PayLine> lines;
}

class OwnPays {
  const OwnPays({required this.items, this.estimate});

  final List<OwnPay> items;
  final OwnPay? estimate;
}

class PayrollSettings {
  const PayrollSettings({
    required this.fourEyes,
    required this.employeeSeesEstimate,
    required this.overtimeWeeklyHours,
    this.overtimePercent,
  });

  final bool fourEyes;
  final bool employeeSeesEstimate;
  final double overtimeWeeklyHours;

  /// `null` : heures supplémentaires signalées, jamais calculées.
  final double? overtimePercent;
}
