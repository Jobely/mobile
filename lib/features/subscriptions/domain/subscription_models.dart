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
    this.annualPrice,
    this.isCurrent = false,
    this.collaboratorLimit,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final String tagline;
  final Money monthlyPrice;

  /// `null` = formule vendue au mois seulement.
  final Money? annualPrice;
  final bool isCurrent;

  /// `null` = illimité.
  final int? collaboratorLimit;
  final bool isRecommended;

  Money priceFor(BillingCycle cycle) => cycle == BillingCycle.monthly
      ? monthlyPrice
      : annualPrice ?? monthlyPrice;
}

class PlanCatalog {
  const PlanCatalog({
    required this.plans,
    this.trialDays,
    this.annualSavingsPercent,
  });

  final List<SubscriptionPlan> plans;

  /// Jours d'essai restants ; `null` = pas d'essai en cours.
  final int? trialDays;
  final int? annualSavingsPercent;

  bool get hasAnnualPrices =>
      plans.any((SubscriptionPlan p) => p.annualPrice != null);

  SubscriptionPlan? get recommended =>
      plans.where((SubscriptionPlan p) => p.isRecommended).firstOrNull ??
      plans.where((SubscriptionPlan p) => p.isCurrent).firstOrNull ??
      plans.firstOrNull;

  SubscriptionPlan? byId(String? id) =>
      plans.where((SubscriptionPlan p) => p.id == id).firstOrNull;
}

class TrialInfo {
  const TrialInfo({required this.days, required this.endsAt});

  final int days;
  final DateTime endsAt;
}

/// Effet d'un changement de formule, décidé par le serveur.
enum CheckoutKind {
  /// À payer maintenant.
  payment,

  /// Prend effet à la fin de la période payée, sans paiement aujourd'hui.
  scheduled,

  /// Annule un changement programmé.
  keep,
}

/// Devis calculé par le serveur : montant, renouvellement et moyens de paiement
/// disponibles pour le pays de l'entreprise.
class CheckoutQuote {
  const CheckoutQuote({
    required this.planId,
    required this.planName,
    required this.cycle,
    required this.amount,
    required this.renewalDate,
    required this.availableMethods,
    this.kind = CheckoutKind.payment,
    this.startDate,
    this.credit,
    this.hostedPage = false,
    this.isRenewal = false,
  });

  final String planId;
  final String planName;
  final BillingCycle cycle;
  final Money amount;
  final DateTime renewalDate;
  final List<PaymentMethodType> availableMethods;
  final CheckoutKind kind;
  final DateTime? startDate;

  /// Temps restant de la formule actuelle, déjà déduit du montant.
  final Money? credit;

  /// Paiement sur la page du prestataire : le moyen se choisit là-bas.
  final bool hostedPage;

  /// Même formule ou changement déjà programmé, pour la période suivante.
  final bool isRenewal;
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
  const PaymentRequest({required this.quote, required this.method, this.card});

  final CheckoutQuote quote;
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
