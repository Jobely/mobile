import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';

/// Ouvre une page web ; `false` si rien n'a pu être ouvert.
typedef UrlOpener = Future<bool> Function(Uri url);

/// Prix, droits et paiements viennent du serveur. Le paiement se fait sur la
/// page du prestataire : aucun numéro de carte ne passe par l'application.
class ApiSubscriptionRepository implements SubscriptionRepository {
  ApiSubscriptionRepository(
    this._api, {
    required this.openUrl,
    this.onPaid,
    this.pollInterval = const Duration(seconds: 3),
  });

  final ApiClient _api;
  final UrlOpener openUrl;

  /// Referme la page de paiement quand la plateforme le permet.
  final Future<void> Function()? onPaid;
  final Duration pollInterval;

  int _waiting = 0;

  @override
  Future<PlanCatalog> loadPlans() async {
    final JsonMap json = await _api.get('/subscription/plans');
    final JsonMap subscription = await _api.get('/subscription');
    if (!(json['available'] as bool)) {
      throw const AppFailure(AppFailureType.planUnavailable);
    }
    final List<SubscriptionPlan> plans = <SubscriptionPlan>[
      for (final JsonMap p in (json['plans'] as List<dynamic>).cast<JsonMap>())
        // Sans prix : offre sur demande, proposée par le lien de contact.
        if (_price(p, 'month') case final Money monthly)
          SubscriptionPlan(
            id: p['id'] as String,
            name: p['name'] as String,
            tagline: p['description'] as String? ?? '',
            monthlyPrice: monthly,
            annualPrice: _price(p, 'year'),
            isCurrent: p['isCurrent'] as bool,
            collaboratorLimit:
                (p['entitlements'] as JsonMap)['max_employees'] as int?,
          ),
    ];
    return PlanCatalog(
      trialDays: _trial(subscription)?.days,
      annualSavingsPercent: _annualSavings(plans),
      plans: plans,
    );
  }

  /// Économie vraie pour toutes les offres : la plus faible, arrondie en
  /// dessous. Calculée sur les prix du serveur, jamais écrite dans l'app.
  static int? _annualSavings(List<SubscriptionPlan> plans) {
    int? lowest;
    for (final SubscriptionPlan p in plans) {
      final int year = p.monthlyPrice.minorUnits * 12;
      if (year == 0) continue;
      final int saved = year - (p.annualPrice?.minorUnits ?? year);
      final int percent = saved * 100 ~/ year;
      if (lowest == null || percent < lowest) lowest = percent;
    }
    return lowest == null || lowest <= 0 ? null : lowest;
  }

  /// L'essai démarre à l'inscription : il est lu, jamais activé ici.
  @override
  Future<TrialInfo> startTrial() async {
    final TrialInfo? trial = _trial(await _api.get('/subscription'));
    if (trial == null) throw const AppFailure(AppFailureType.planUnavailable);
    return trial;
  }

  @override
  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  }) async {
    final JsonMap q = await _api.post(
      '/subscription/quote',
      _change(planId, cycle),
    );
    final JsonMap catalog = await _api.get('/subscription/plans');
    final JsonMap plan = (catalog['plans'] as List<dynamic>)
        .cast<JsonMap>()
        .firstWhere((JsonMap p) => p['id'] == planId);
    return _quote(
      q,
      planName: plan['name'] as String,
      methods: catalog['paymentMethods'] as List<dynamic>,
    );
  }

  @override
  Future<CheckoutQuote> prepareRenewal() async {
    final JsonMap q = await _api.post('/subscription/quote');
    final JsonMap subscription = await _api.get('/subscription');
    final JsonMap catalog = await _api.get('/subscription/plans');
    // Pas de recherche dans le catalogue : une formule retirée de la vente
    // reste renouvelable. Formule différente = changement déjà programmé.
    final JsonMap current = subscription['plan'] as JsonMap;
    final JsonMap plan = current['id'] == q['planId']
        ? current
        : subscription['next'] as JsonMap;
    return _quote(
      q,
      planName: plan['name'] as String,
      methods: catalog['paymentMethods'] as List<dynamic>,
      isRenewal: true,
    );
  }

  static CheckoutQuote _quote(
    JsonMap q, {
    required String planName,
    required List<dynamic> methods,
    bool isRenewal = false,
  }) {
    final String currency = q['currency'] as String;
    final Money credit = Money.parse(q['credit'] as String, currency);
    return CheckoutQuote(
      planId: q['planId'] as String,
      planName: planName,
      cycle: _cycle(q['interval']),
      kind: switch (q['kind']) {
        'schedule' => CheckoutKind.scheduled,
        'keep' => CheckoutKind.keep,
        _ => CheckoutKind.payment,
      },
      amount: Money.parse(q['total'] as String, currency),
      credit: credit.minorUnits > 0 ? credit : null,
      startDate: _date(q['periodStart']),
      renewalDate: _date(q['periodEnd'])!,
      hostedPage: true,
      isRenewal: isRenewal,
      availableMethods: <PaymentMethodType>[
        for (final Object? m in methods)
          if (m == 'card')
            PaymentMethodType.card
          else if (m == 'mobile_money')
            PaymentMethodType.mobileMoney,
      ],
    );
  }

  @override
  Future<PaymentReceipt> pay(PaymentRequest request) async {
    final int waiting = ++_waiting;
    final JsonMap? invoice =
        (request.quote.isRenewal
                ? await _api.post('/subscription/renew')
                : await _api.post(
                    '/subscription/change',
                    _change(request.quote.planId, request.quote.cycle),
                  ))['invoice']
            as JsonMap?;
    if (invoice == null) {
      throw const AppFailure(AppFailureType.planUnavailable);
    }
    // Rien à encaisser (temps restant suffisant) : déjà réglée par le serveur.
    if (invoice['status'] == 'paid') return _receipt(invoice);

    final String path = '/subscription/invoices/${invoice['id']}';
    final JsonMap page;
    try {
      page = await _api.post('$path/pay');
    } on AppFailure catch (e) {
      // Paiement précédent confirmé entre-temps : la facture est déjà réglée.
      if (e.type != AppFailureType.planUnavailable) rethrow;
      final JsonMap current = await _api.get(path);
      if (current['status'] != 'paid') rethrow;
      return _receipt(current);
    }
    _checkStillWaiting(waiting);
    if (!await openUrl(Uri.parse(page['url'] as String))) {
      throw const AppFailure(AppFailureType.paymentUnavailable);
    }

    final DateTime deadline = _date(page['expiresAt'])!;
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(pollInterval);
      _checkStillWaiting(waiting);
      final JsonMap current;
      try {
        current = await _api.post('$path/refresh');
      } on AppFailure catch (e) {
        // Une coupure ne dit rien du paiement : continuer d'attendre.
        if (_temporary.contains(e.type)) continue;
        rethrow;
      }
      _checkStillWaiting(waiting);
      if (current['status'] == 'paid') {
        await onPaid?.call();
        return _receipt(current);
      }
      if (current['lastPayment'] == 'failed') {
        throw const AppFailure(AppFailureType.paymentDeclined);
      }
    }
    throw const AppFailure(AppFailureType.paymentUnconfirmed);
  }

  static const Set<AppFailureType> _temporary = <AppFailureType>{
    AppFailureType.network,
    AppFailureType.rateLimited,
    AppFailureType.paymentUnavailable,
  };

  @override
  void stopWaiting() => _waiting++;

  void _checkStillWaiting(int waiting) {
    if (waiting != _waiting) {
      throw const AppFailure(AppFailureType.paymentUnconfirmed);
    }
  }

  @override
  Future<void> applyChange(CheckoutQuote quote) =>
      _api.post('/subscription/change', _change(quote.planId, quote.cycle));

  static JsonMap _change(String planId, BillingCycle cycle) =>
      <String, dynamic>{'planId': planId, 'interval': _interval(cycle)};

  static String _interval(BillingCycle cycle) =>
      cycle == BillingCycle.annual ? 'year' : 'month';

  static BillingCycle _cycle(Object? interval) =>
      interval == 'year' ? BillingCycle.annual : BillingCycle.monthly;

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();

  static TrialInfo? _trial(JsonMap subscription) {
    if (subscription['state'] != 'trialing') return null;
    final DateTime endsAt = _date(subscription['trialEndsAt'])!;
    final int hours = endsAt.difference(DateTime.now()).inHours + 1;
    return TrialInfo(days: (hours / 24).ceil(), endsAt: endsAt);
  }

  static Money? _price(JsonMap plan, String interval) {
    for (final JsonMap p in (plan['prices'] as List<dynamic>).cast<JsonMap>()) {
      if (p['interval'] == interval) {
        return Money.parse(p['amount'] as String, p['currency'] as String);
      }
    }
    return null;
  }

  static PaymentReceipt _receipt(JsonMap invoice) => PaymentReceipt(
    planName: invoice['plan'] as String,
    cycle: _cycle(invoice['interval']),
    amount: Money.parse(
      invoice['total'] as String,
      invoice['currency'] as String,
    ),
    nextRenewalDate: _date(invoice['periodEnd'])!,
  );
}
