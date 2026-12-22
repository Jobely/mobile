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

class SubscriptionOverview {
  const SubscriptionOverview({
    required this.planName,
    required this.cycle,
    required this.isActive,
    required this.nextBillingDate,
    required this.seatsUsed,
    required this.invoices,
    this.seatLimit,
  });

  final String planName;
  final BillingCycle cycle;
  final bool isActive;
  final DateTime nextBillingDate;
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
  const BillingRestriction({
    required this.graceUntil,
    required this.capabilities,
  });

  final DateTime graceUntil;
  final List<CapabilityState> capabilities;
}
