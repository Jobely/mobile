import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/domain/billing_repository.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';

class ApiBillingAdminRepository implements BillingAdminRepository {
  const ApiBillingAdminRepository(this._api);

  final ApiClient _api;

  @override
  Future<SubscriptionOverview> loadSubscription() async {
    final JsonMap s = await _api.get('/subscription');
    final JsonMap invoices = await _api.get('/subscription/invoices');
    final JsonMap? next = s['next'] as JsonMap?;
    final SubscriptionStatus status = switch (s['state']) {
      'trialing' => SubscriptionStatus.trial,
      'active' => SubscriptionStatus.active,
      'grace' => SubscriptionStatus.grace,
      _ => SubscriptionStatus.inactive,
    };
    return SubscriptionOverview(
      planName: (s['plan'] as JsonMap)['name'] as String,
      status: status,
      cycle: switch (s['interval']) {
        'year' => BillingCycle.annual,
        'month' => BillingCycle.monthly,
        _ => null,
      },
      nextDate: switch (status) {
        SubscriptionStatus.trial => _date(s['trialEndsAt']),
        SubscriptionStatus.active => _date(s['paidUntil']),
        SubscriptionStatus.grace => _date(s['graceEndsAt']),
        SubscriptionStatus.inactive => null,
      },
      endsAtNextDate: s['cancelAtPeriodEnd'] as bool,
      renewalDue: s['renewalDue'] == true,
      nextPlanName: next?['name'] as String?,
      nextPlanDate: _date(next?['startsAt']),
      seatsUsed: s['employees'] as int,
      seatLimit: s['employeeLimit'] as int?,
      invoices: <Invoice>[
        for (final JsonMap i
            in (invoices['items'] as List<dynamic>).cast<JsonMap>())
          if (i['status'] == 'paid' || i['status'] == 'open')
            Invoice(
              id: i['id'] as String,
              month: _date(i['periodStart'])!,
              amount: Money.parse(
                i['total'] as String,
                i['currency'] as String,
              ),
              paid: i['status'] == 'paid',
            ),
      ],
    );
  }

  @override
  Future<void> cancelSubscription() => _api.post('/subscription/cancel');

  @override
  Future<void> resumeSubscription() => _api.post('/subscription/resume');

  /// L'accès est entièrement fermé : seule la régularisation reste ouverte.
  @override
  Future<BillingRestriction> loadRestriction() async =>
      const BillingRestriction(
        capabilities: <CapabilityState>[
          CapabilityState(
            capability: RestrictedCapability.regularize,
            available: true,
          ),
          CapabilityState(
            capability: RestrictedCapability.viewData,
            available: false,
          ),
          CapabilityState(
            capability: RestrictedCapability.createEmployees,
            available: false,
          ),
        ],
      );

  @override
  Future<void> requestCompanyDataExport() => notConfigured();

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();
}
