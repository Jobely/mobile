import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/dev/demo/demo_base.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

class DemoAuthRepository extends DemoBase implements AuthRepository {
  DemoAuthRepository(super.ref);

  /// `admin@…` `finance@…` `manager@…` choisissent le profil ; `wrong` échoue.
  @override
  Future<AppSession> signIn({
    required String email,
    required String password,
  }) => simulate(() {
    if (password == 'wrong') {
      throw const AppFailure(AppFailureType.invalidCredentials);
    }
    final String e = email.toLowerCase();
    if (e.startsWith('admin')) return DemoSessions.admin;
    if (e.startsWith('finance') || e.startsWith('rh')) {
      return DemoSessions.finance;
    }
    if (e.startsWith('manager')) return DemoSessions.manager;
    return DemoSessions.employee;
  });

  @override
  Future<void> requestPasswordReset({required String email}) => simulate(() {});

  /// Code accepté en démo : 123456.
  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) => simulate(() {
    if (code != '123456') {
      throw const AppFailure(AppFailureType.invalidCode);
    }
    return 'demo-reset-token';
  });

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) => simulate(() {});

  @override
  Future<InvitationPreview> loadInvitation(String token) => simulate(
    () => const InvitationPreview(
      companyName: 'Atelier Démo',
      email: 'nouveau@atelier-demo.com',
    ),
  );

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
  }) => simulate(() => DemoSessions.employee);

  @override
  Future<void> signOut() => simulate(() {});
}

class DemoCompanyRepository extends DemoBase implements CompanyRepository {
  DemoCompanyRepository(super.ref);

  @override
  Future<CompanySetupOptions> loadSetupOptions() => simulate(
    () => const CompanySetupOptions(
      defaultCountryCode: 'DE',
      countries: <CountryOption>[
        CountryOption(
          code: 'DE',
          name: 'Allemagne',
          timeZones: <String>['Europe/Berlin'],
        ),
        CountryOption(
          code: 'FR',
          name: 'France',
          timeZones: <String>['Europe/Paris'],
        ),
        CountryOption(
          code: 'TG',
          name: 'Togo',
          timeZones: <String>['Africa/Lome'],
        ),
      ],
      headcountRanges: <HeadcountRange>[
        HeadcountRange(id: 'r1', min: 1, max: 10),
        HeadcountRange(id: 'r2', min: 11, max: 50),
        HeadcountRange(id: 'r3', min: 51, max: 250),
        HeadcountRange(id: 'r4', min: 250),
      ],
    ),
  );

  @override
  Future<void> createCompany(CompanyDraft draft) => simulate(() {});
}

class DemoSubscriptionRepository extends DemoBase
    implements SubscriptionRepository {
  DemoSubscriptionRepository(super.ref);

  static const List<SubscriptionPlan> _plans = <SubscriptionPlan>[
    SubscriptionPlan(
      id: 'starter',
      name: 'Starter',
      tagline: 'fonctions essentielles',
      collaboratorLimit: 10,
      monthlyPrice: Money(minorUnits: 1900, currency: 'EUR'),
      annualPrice: Money(minorUnits: 19000, currency: 'EUR'),
    ),
    SubscriptionPlan(
      id: 'business',
      name: 'Business',
      tagline: 'RH avancée',
      collaboratorLimit: 50,
      isRecommended: true,
      monthlyPrice: Money(minorUnits: 4900, currency: 'EUR'),
      annualPrice: Money(minorUnits: 49000, currency: 'EUR'),
    ),
    SubscriptionPlan(
      id: 'professional',
      name: 'Professional',
      tagline: 'automatisations et rapports',
      collaboratorLimit: 250,
      monthlyPrice: Money(minorUnits: 9900, currency: 'EUR'),
      annualPrice: Money(minorUnits: 99000, currency: 'EUR'),
    ),
  ];

  @override
  Future<PlanCatalog> loadPlans() => simulate(
    () => const PlanCatalog(
      plans: _plans,
      trialDays: 7,
      annualSavingsPercent: 17,
    ),
  );

  @override
  Future<TrialInfo> startTrial() => simulate(
    () =>
        TrialInfo(days: 7, endsAt: DemoBase.today.add(const Duration(days: 7))),
  );

  @override
  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  }) => simulate(() {
    final SubscriptionPlan plan = _plans.firstWhere(
      (SubscriptionPlan p) => p.id == planId,
    );
    return CheckoutQuote(
      id: 'demo-quote',
      planName: plan.name,
      cycle: cycle,
      amount: plan.priceFor(cycle),
      renewalDate: DemoBase.today.add(
        Duration(days: cycle == BillingCycle.monthly ? 30 : 365),
      ),
      availableMethods: const <PaymentMethodType>[
        PaymentMethodType.card,
        PaymentMethodType.paypal,
        PaymentMethodType.sepa,
        PaymentMethodType.mobileMoney,
      ],
    );
  });

  /// Paiement fictif : succès après 1,5 s, ou refus si « échec de paiement » est activé.
  @override
  Future<PaymentReceipt> pay(PaymentRequest request) => simulate(() {
    if (settings.failPayment) {
      throw const AppFailure(AppFailureType.paymentDeclined);
    }
    return PaymentReceipt(
      planName: 'Business',
      cycle: BillingCycle.monthly,
      amount: const Money(minorUnits: 4900, currency: 'EUR'),
      nextRenewalDate: DemoBase.today.add(const Duration(days: 30)),
    );
  }, delay: const Duration(milliseconds: 1500));
}

class DemoInvitationRepository extends DemoBase
    implements InvitationRepository {
  DemoInvitationRepository(super.ref);

  final List<TeamInvitation> _items = <TeamInvitation>[
    const TeamInvitation(
      id: '1',
      displayName: 'Amina K.',
      email: 'amina@atelier-demo.com',
      status: InvitationStatus.accepted,
    ),
    const TeamInvitation(
      id: '2',
      displayName: 'Sara M.',
      email: 'sara@atelier-demo.com',
      status: InvitationStatus.pending,
    ),
    const TeamInvitation(
      id: '3',
      email: 'ancien@atelier-demo.com',
      status: InvitationStatus.expired,
    ),
  ];

  @override
  Future<InvitationOverview> loadOverview() => simulate(
    () => InvitationOverview(
      usedSeats: 3 + (settings.emptyData ? 0 : _items.length - 3),
      seatLimit: 50,
      defaultRoleId: 'employee',
      roles: const <InvitableRole>[
        InvitableRole(id: 'employee', label: 'Collaborateur'),
        InvitableRole(id: 'team_leader', label: "Chef d'équipe"),
        InvitableRole(id: 'hr', label: 'Responsable RH'),
      ],
      invitations: settings.emptyData
          ? const <TeamInvitation>[]
          : List<TeamInvitation>.of(_items),
    ),
  );

  @override
  Future<void> invite({required String email, required String roleId}) =>
      simulate(() {
        _items.add(
          TeamInvitation(
            id: '${_items.length + 1}',
            email: email,
            status: InvitationStatus.pending,
          ),
        );
      });
}

class DemoLegalRepository extends DemoBase implements LegalRepository {
  DemoLegalRepository(super.ref);

  @override
  Future<PrivacyPolicy> loadPrivacyPolicy() => simulate(
    () => PrivacyPolicy(
      lastUpdated: DemoBase.today.subtract(const Duration(days: 40)),
      summary: 'Texte de démonstration : le contenu juridique réel est fourni et versionné par le serveur.',
      sections: const <PolicySection>[
        PolicySection(
          title: 'Données collectées',
          body: 'Exemple de contenu pour valider la mise en page.',
        ),
        PolicySection(
          title: 'Durée de conservation',
          body: 'Exemple de contenu pour valider la mise en page.',
        ),
        PolicySection(
          title: 'Vos droits',
          body: "Accès, rectification, suppression : exemple de contenu.",
        ),
      ],
    ),
  );
}

class DemoSupportRepository extends DemoBase implements SupportRepository {
  DemoSupportRepository(super.ref);

  @override
  Future<ContactInfo> loadContactInfo() => simulate(
    () => const ContactInfo(
      responseHours: 48,
      topics: <ContactTopic>[
        ContactTopic(id: 'enterprise', label: 'Entreprise'),
        ContactTopic(id: 'support', label: 'Support'),
        ContactTopic(id: 'billing', label: 'Facturation'),
      ],
    ),
  );

  @override
  Future<void> sendMessage(ContactMessage message) => simulate(() {});
}
