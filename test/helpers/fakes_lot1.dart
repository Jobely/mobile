import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

class FakeCompanyRepository implements CompanyRepository {
  CompanyDraft? created;

  @override
  Future<CompanySetupOptions> loadSetupOptions() async =>
      const CompanySetupOptions(
        countries: <CountryOption>[
          CountryOption(
            code: 'DE',
            name: 'Allemagne',
            currency: 'EUR',
            timeZones: <String>['Europe/Berlin'],
          ),
          CountryOption(
            code: 'TG',
            name: 'Togo',
            currency: 'XOF',
            timeZones: <String>['Africa/Lome'],
          ),
        ],
        headcountRanges: <HeadcountRange>[
          HeadcountRange(id: 'r1', min: 1, max: 10),
          HeadcountRange(id: 'r2', min: 250),
        ],
        legal: (terms: 't1', privacy: 'p1'),
      );

  @override
  Future<AppSession> createCompany(CompanyDraft draft) async {
    created = draft;
    return const AppSession(
      userId: 'u1',
      companyId: 'c1',
      displayName: 'Awa K.',
      firstName: 'Awa',
    );
  }
}

class FakeSubscriptionRepository implements SubscriptionRepository {
  FakeSubscriptionRepository({this.failure});

  final AppFailure? failure;

  static const SubscriptionPlan starter = SubscriptionPlan(
    id: 'starter',
    name: 'Starter',
    tagline: 'fonctions essentielles',
    collaboratorLimit: 10,
    monthlyPrice: Money(minorUnits: 1000, currency: 'EUR'),
    annualPrice: Money(minorUnits: 10000, currency: 'EUR'),
  );
  static const SubscriptionPlan business = SubscriptionPlan(
    id: 'business',
    name: 'Business',
    tagline: 'RH avancée',
    collaboratorLimit: 50,
    isRecommended: true,
    monthlyPrice: Money(minorUnits: 2500, currency: 'EUR'),
    annualPrice: Money(minorUnits: 25000, currency: 'EUR'),
  );

  @override
  Future<PlanCatalog> loadPlans() async {
    if (failure != null) throw failure!;
    return const PlanCatalog(
      plans: <SubscriptionPlan>[starter, business],
      trialDays: 7,
      annualSavingsPercent: 17,
    );
  }

  @override
  Future<TrialInfo> startTrial() async =>
      TrialInfo(days: 7, endsAt: DateTime(2027, 1, 1));

  @override
  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  }) async => CheckoutQuote(
    planId: planId,
    planName: 'Business',
    cycle: cycle,
    amount: const Money(minorUnits: 25000, currency: 'EUR'),
    renewalDate: DateTime(2027, 12, 21),
    availableMethods: const <PaymentMethodType>[
      PaymentMethodType.card,
      PaymentMethodType.paypal,
    ],
  );

  @override
  Future<CheckoutQuote> prepareRenewal() =>
      prepareCheckout(planId: 'business', cycle: BillingCycle.annual);

  @override
  Future<PaymentReceipt> pay(PaymentRequest request) async {
    if (failure != null) throw failure!;
    return PaymentReceipt(
      planName: 'Business',
      cycle: BillingCycle.annual,
      amount: const Money(minorUnits: 25000, currency: 'EUR'),
      nextRenewalDate: DateTime(2027, 12, 21),
    );
  }

  @override
  void stopWaiting() {}

  @override
  Future<void> applyChange(CheckoutQuote quote) async {}
}

class FakeInvitationRepository implements InvitationRepository {
  FakeInvitationRepository({this.usedSeats = 3, this.seatLimit = 10});

  final int usedSeats;
  final int? seatLimit;
  final List<InvitationDraft> invited = <InvitationDraft>[];

  @override
  Future<InvitationOverview> loadOverview() async => InvitationOverview(
    usedSeats: usedSeats,
    seatLimit: seatLimit,
    defaultRoleId: 'employee',
    roles: const <InvitableRole>[
      InvitableRole(id: 'employee', label: 'Collaborateur'),
    ],
    invitations: const <TeamInvitation>[
      TeamInvitation(
        id: '1',
        displayName: 'Amina K.',
        email: 'amina@entreprise.com',
        status: InvitationStatus.accepted,
      ),
      TeamInvitation(
        id: '2',
        displayName: 'Sara M.',
        email: 'sara@entreprise.com',
        status: InvitationStatus.pending,
      ),
    ],
  );

  @override
  Future<String?> invite(InvitationDraft draft) async {
    invited.add(draft);
    return draft.asLink ? 'https://app.test/activate?token=abc' : null;
  }
}
