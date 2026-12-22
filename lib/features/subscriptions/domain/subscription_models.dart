import 'package:jobely/core/domain/money.dart';

enum BillingCycle { monthly, annual }

enum PaymentMethodType { card, paypal, sepa, mobileMoney }

/// Formule commerciale. Prix, limites et libellés viennent du backend
/// (configurables depuis l'administration globale).
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.tagline,
    required this.monthlyPrice,
    required this.annualPrice,
    this.collaboratorLimit,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final String tagline;
  final Money monthlyPrice;
  final Money annualPrice;

  /// `null` = illimité.
  final int? collaboratorLimit;
  final bool isRecommended;

  Money priceFor(BillingCycle cycle) =>
      cycle == BillingCycle.monthly ? monthlyPrice : annualPrice;
}

class PlanCatalog {
  const PlanCatalog({
    required this.plans,
    required this.trialDays,
    this.annualSavingsPercent,
  });

  final List<SubscriptionPlan> plans;
  final int trialDays;
  final int? annualSavingsPercent;

  SubscriptionPlan? get recommended =>
      plans.where((SubscriptionPlan p) => p.isRecommended).firstOrNull ??
      plans.firstOrNull;

  SubscriptionPlan? byId(String? id) =>
      plans.where((SubscriptionPlan p) => p.id == id).firstOrNull;
}

class TrialInfo {
  const TrialInfo({required this.days, required this.endsAt});

  final int days;
  final DateTime endsAt;
}

/// Devis calculé par le serveur : montant, renouvellement et moyens de paiement
/// disponibles pour le pays de l'entreprise.
class CheckoutQuote {
  const CheckoutQuote({
    required this.id,
    required this.planName,
    required this.cycle,
    required this.amount,
    required this.renewalDate,
    required this.availableMethods,
  });

  final String id;
  final String planName;
  final BillingCycle cycle;
  final Money amount;
  final DateTime renewalDate;
  final List<PaymentMethodType> availableMethods;
}

/// Données de carte saisies par l'utilisateur. Transmises une seule fois au
/// prestataire de paiement : jamais stockées, jamais journalisées.
class CardInput {
  const CardInput({
    required this.number,
    required this.holderName,
    required this.expiry,
    required this.securityCode,
  });

  final String number;
  final String holderName;
  final String expiry;
  final String securityCode;

  @override
  String toString() => 'CardInput(***)';
}

class PaymentRequest {
  const PaymentRequest({
    required this.quoteId,
    required this.method,
    this.card,
  });

  final String quoteId;
  final PaymentMethodType method;
  final CardInput? card;
}

class PaymentReceipt {
  const PaymentReceipt({
    required this.planName,
    required this.cycle,
    required this.amount,
    required this.nextRenewalDate,
  });

  final String planName;
  final BillingCycle cycle;
  final Money amount;
  final DateTime nextRenewalDate;
}
