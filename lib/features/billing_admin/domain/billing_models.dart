import 'package:jobely/core/domain/money.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';

class Invoice {
  const Invoice({
    required this.id,
    required this.month,
    required this.amount,
    required this.paid,
  });

  final String id;
  final DateTime month;
  final Money amount;
  final bool paid;
}

enum SubscriptionStatus { trial, active, grace, inactive }

class SubscriptionOverview {
  const SubscriptionOverview({
    required this.planName,
    required this.status,
    required this.seatsUsed,
    required this.invoices,
    this.cycle,
    this.nextDate,
    this.endsAtNextDate = false,
    this.renewalDue = false,
    this.nextPlanName,
    this.nextPlanDate,
    this.seatLimit,
  });

  final String planName;
  final SubscriptionStatus status;

  /// `null` pendant l'essai : rien n'est encore facturé.
  final BillingCycle? cycle;

  /// Fin de l'essai, prochaine facturation ou, après résiliation, fin d'accès.
  final DateTime? nextDate;

  /// Résiliation demandée : l'accès s'arrête à [nextDate].
  final bool endsAtNextDate;

  /// Le serveur attend le paiement de la période suivante (échéance proche).
  final bool renewalDue;
  final String? nextPlanName;
  final DateTime? nextPlanDate;
  final int seatsUsed;
  final int? seatLimit;
  final List<Invoice> invoices;
}

enum RestrictedCapability { viewData, regularize, exportData, createEmployees }

class CapabilityState {
  const CapabilityState({required this.capability, required this.available});

  final RestrictedCapability capability;
  final bool available;
}

/// Restriction progressive après un défaut de paiement : les données ne sont
/// jamais supprimées.
class BillingRestriction {
  const BillingRestriction({required this.capabilities, this.graceUntil});

  /// `null` = l'accès est déjà fermé.
  final DateTime? graceUntil;
  final List<CapabilityState> capabilities;

  bool allows(RestrictedCapability capability) => capabilities.any(
    (CapabilityState c) => c.capability == capability && c.available,
  );
}
