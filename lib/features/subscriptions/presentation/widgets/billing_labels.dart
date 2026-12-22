import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';

extension BillingCycleLabels on BillingCycle {
  String label(AppLocalizations l10n) => switch (this) {
    BillingCycle.monthly => l10n.plansCycleMonthly,
    BillingCycle.annual => l10n.plansCycleAnnual,
  };

  String perPeriod(AppLocalizations l10n) => switch (this) {
    BillingCycle.monthly => l10n.plansPerMonth,
    BillingCycle.annual => l10n.plansPerYear,
  };
}

extension PaymentMethodLabels on PaymentMethodType {
  String title(AppLocalizations l10n) => switch (this) {
    PaymentMethodType.card => l10n.paymentMethodCard,
    PaymentMethodType.paypal => l10n.paymentMethodPaypal,
    PaymentMethodType.sepa => l10n.paymentMethodSepa,
    PaymentMethodType.mobileMoney => l10n.paymentMethodMobileMoney,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    PaymentMethodType.card => l10n.paymentMethodCardHint,
    PaymentMethodType.paypal => l10n.paymentMethodPaypalHint,
    PaymentMethodType.sepa => l10n.paymentMethodSepaHint,
    PaymentMethodType.mobileMoney => l10n.paymentMethodMobileMoneyHint,
  };
}
