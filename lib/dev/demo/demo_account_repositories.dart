import 'dart:ui';

import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/dev/demo/demo_base.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/features/account_deletion/domain/account_deletion.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/domain/subscription_repository.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

class DemoAuthRepository extends DemoBase implements AuthRepository {
  DemoAuthRepository(super.ref);

  /// `admin@…` `finance@…` `manager@…` choisissent le profil ; `wrong` échoue ;
  /// `code` et `choix` montrent les étapes de la connexion (code : 123456).
  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
    String? code,
    String? companyId,
  }) => simulate(() {
    if (password == 'wrong') {
      throw const AppFailure(AppFailureType.invalidCredentials);
    }
    if (password == 'code') {
      if (code == null) return const SecondFactorRequired();
      if (code != '123456') throw const AppFailure(AppFailureType.invalidCode);
    }
    if (password == 'choix' && companyId == null) {
      return const CompanyChoiceRequired(<CompanyChoice>[
        (id: 'c1', name: 'Atelier Démo'),
        (id: 'c2', name: 'Boutique Démo'),
      ]);
    }
    final String e = email.toLowerCase();
    return SignedIn(
      e.startsWith('admin')
          ? DemoSessions.admin
          : e.startsWith('finance') || e.startsWith('rh')
          ? DemoSessions.finance
          : e.startsWith('manager')
          ? DemoSessions.manager
          : DemoSessions.employee,
    );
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
    LegalVersions? legal,
    String? code,
  }) => simulate(() => DemoSessions.employee);

  @override
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  }) => simulate(() => DemoSessions.employee);

  @override
  Future<void> confirmPassword(String password) => simulate(() {});

  @override
  Future<String> sendEmailCode({String? newEmail}) =>
      simulate(() => newEmail ?? 'demo@atelier-demo.com');

  @override
  Future<void> confirmEmail(String code) => simulate(() {
    if (code != '123456') {
      throw const AppFailure(AppFailureType.invalidCode);
    }
  });

  @override
  Future<void> signOut() => simulate(() {});

  @override
  Future<AppSession?> restoreSession() async => ref.read(sessionProvider);
}

class DemoCompanyRepository extends DemoBase implements CompanyRepository {
  DemoCompanyRepository(super.ref);

  @override
  Future<CompanySetupOptions> loadSetupOptions() => simulate(
    () => const CompanySetupOptions(
      countries: <CountryOption>[
        CountryOption(
          code: 'DE',
          name: 'Allemagne',
          currency: 'EUR',
          timeZones: <String>['Europe/Berlin'],
        ),
        CountryOption(
          code: 'FR',
          name: 'France',
          currency: 'EUR',
          timeZones: <String>['Europe/Paris'],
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
        HeadcountRange(id: 'r2', min: 11, max: 50),
        HeadcountRange(id: 'r3', min: 51, max: 250),
        HeadcountRange(id: 'r4', min: 250),
      ],
    ),
  );

  @override
  Future<AppSession> createCompany(CompanyDraft draft) =>
      simulate(() => DemoSessions.admin);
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
      planId: plan.id,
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

  @override
  Future<CheckoutQuote> prepareRenewal() =>
      prepareCheckout(planId: 'business', cycle: BillingCycle.annual);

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

  @override
  void stopWaiting() {}

  @override
  Future<void> applyChange(CheckoutQuote quote) => simulate(() {});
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
  Future<String?> invite(InvitationDraft draft) => simulate(() {
    _items.add(
      TeamInvitation(
        id: '${_items.length + 1}',
        displayName: '${draft.firstName} ${draft.lastName}',
        email: draft.email,
        status: InvitationStatus.pending,
      ),
    );
    return draft.asLink ? 'https://demo.invalid/activate?token=demo' : null;
  });
}

class DemoLegalRepository extends DemoBase implements LegalRepository {
  DemoLegalRepository(super.ref);

  @override
  Future<LegalText> load(LegalDocument document, Locale locale) => simulate(
    () => LegalText(
      lastUpdated: DemoBase.today.subtract(const Duration(days: 40)),
      summary: 'Texte de démonstration : le contenu juridique réel est fourni et versionné par le serveur.',
      sections: const <LegalSection>[
        LegalSection(
          title: 'Données collectées',
          body: 'Exemple de contenu pour valider la mise en page.',
        ),
        LegalSection(
          title: 'Durée de conservation',
          body: 'Exemple de contenu pour valider la mise en page.',
        ),
        LegalSection(
          title: 'Vos droits',
          body: "Accès, rectification, suppression : exemple de contenu.",
        ),
      ],
    ),
  );
}

class DemoAccountDeletionRepository extends DemoBase
    implements AccountDeletionRepository {
  DemoAccountDeletionRepository(super.ref);

  static const int _days = 30;
  DateTime? _plannedAt;

  @override
  Future<AccountDeletion> load() => simulate(
    () => AccountDeletion(
      days: _days,
      plannedAt: _plannedAt,
      companies: <DeletedCompany>[
        if (ref.read(sessionProvider)?.isOwner ?? false)
          const DeletedCompany(name: 'Atelier Démo', people: 12),
      ],
    ),
  );

  @override
  Future<DateTime?> request() => simulate(
    () => _plannedAt = ref.read(sessionProvider)?.isOwner ?? false
        ? DemoBase.today.add(const Duration(days: _days))
        : null,
  );

  @override
  Future<void> cancel() => simulate(() => _plannedAt = null);
}

class DemoSupportRepository extends DemoBase implements SupportRepository {
  DemoSupportRepository(super.ref);

  @override
  Future<ContactInfo> loadContactInfo() =>
      simulate(() => const ContactInfo(email: 'contact@atelier-demo.com'));

  @override
  Future<bool> openMessage(ContactMessage message) => simulate(() => true);
}
