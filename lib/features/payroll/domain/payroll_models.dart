import 'package:jobely/core/domain/money.dart';

enum PayMode { hourly, monthly }

class PayrollHistoryItem {
  const PayrollHistoryItem({required this.month, required this.paid});

  final DateTime month;
  final bool paid;
}

/// Estimation personnelle (indicative, non contractuelle).
class PayrollEstimate {
  const PayrollEstimate({
    required this.month,
    required this.estimatedAmount,
    required this.validatedMinutes,
    required this.pendingMinutes,
    required this.payMode,
    required this.history,
  });

  final DateTime month;
  final Money estimatedAmount;
  final int validatedMinutes;
  final int pendingMinutes;
  final PayMode payMode;
  final List<PayrollHistoryItem> history;
}

enum PayslipStatus { available, inValidation, upcoming }

class Payslip {
  const Payslip({required this.id, required this.month, required this.status});

  final String id;
  final DateTime month;
  final PayslipStatus status;
}

enum PayrollStepKind {
  preparation,
  calculation,
  verification,
  validation,
  payment,
}

enum PayrollStepState { done, current, upcoming }

class PayrollStep {
  const PayrollStep({required this.kind, required this.state});

  final PayrollStepKind kind;
  final PayrollStepState state;
}

/// Période de paie à valider par une personne autorisée (aucun montant ici).
class PayrollRun {
  const PayrollRun({
    required this.id,
    required this.month,
    required this.steps,
    required this.payslipsCalculated,
    required this.anomalies,
    required this.canValidate,
  });

  final String id;
  final DateTime month;
  final List<PayrollStep> steps;
  final int payslipsCalculated;
  final int anomalies;
  final bool canValidate;
}
