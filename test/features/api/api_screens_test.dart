import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/companies/presentation/pages/create_company_page.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:jobely/features/home/presentation/pages/home_page.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_method_page.dart';
import 'package:jobely/features/subscriptions/presentation/pages/plan_selection_page.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:jobely/features/team_invitations/presentation/pages/invite_team_page.dart';
import 'package:jobely/features/team_invitations/presentation/providers/invitation_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fakes_lot1.dart';
import '../../helpers/pump_app.dart';

/// Formules et devis tels que les renvoie l'API : mois seulement, page hébergée.
class _HostedRepository extends FakeSubscriptionRepository {
  _HostedRepository({
    this.kind = CheckoutKind.payment,
    this.methods = const <PaymentMethodType>[PaymentMethodType.mobileMoney],
  });

  final CheckoutKind kind;
  final List<PaymentMethodType> methods;
  int applied = 0;

  @override
  Future<PlanCatalog> loadPlans() async => const PlanCatalog(
    plans: <SubscriptionPlan>[
      SubscriptionPlan(
        id: 'p1',
        name: 'Basique',
        tagline: '',
        collaboratorLimit: 10,
        monthlyPrice: Money(minorUnits: 9840, currency: 'XOF'),
      ),
    ],
  );

  @override
  Future<CheckoutQuote> prepareCheckout({
    required String planId,
    required BillingCycle cycle,
  }) async => CheckoutQuote(
    planId: planId,
    planName: 'Basique',
    cycle: cycle,
    kind: kind,
    amount: Money(
      minorUnits: kind == CheckoutKind.payment ? 9840 : 0,
      currency: 'XOF',
    ),
    startDate: DateTime(2027, 2, 7),
    renewalDate: DateTime(2027, 3, 7),
    availableMethods: methods,
    hostedPage: true,
  );

  @override
  Future<void> applyChange(CheckoutQuote quote) async => applied++;
}

class _NoHeadcountRepository extends FakeCompanyRepository {
  @override
  Future<CompanySetupOptions> loadSetupOptions() async {
    final CompanySetupOptions o = await super.loadSetupOptions();
    return CompanySetupOptions(
      countries: o.countries,
      headcountRanges: const <HeadcountRange>[],
    );
  }
}

class _SlowSignOut extends FakeAuthRepository {
  @override
  Future<void> signOut() => Future<void>.delayed(
    const Duration(milliseconds: 500),
    () => throw const AppFailure(AppFailureType.network),
  );
}

class _Selected extends PlanSelectionNotifier {
  @override
  PlanSelection build() => const PlanSelection(planId: 'p1');
}

Future<void> _pumpRouter(
  WidgetTester tester,
  GoRouter Function(WidgetRef ref) router,
  List<Override> overrides,
) async {
  GoRouter? created;
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: Consumer(
        builder: (BuildContext _, WidgetRef ref, Widget? _) =>
            MaterialApp.router(
              theme: AppTheme.light(),
              locale: const Locale('fr'),
              routerConfig: created ??= router(ref),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
            ),
      ),
    ),
  );
  // L'écran de bienvenue est animé en continu : pas de `pumpAndSettle`.
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  Future<void> payment(WidgetTester tester, _HostedRepository repo) => pumpApp(
    tester,
    const PaymentMethodPage(),
    overrides: [
      subscriptionRepositoryProvider.overrideWithValue(repo),
      planSelectionProvider.overrideWith(_Selected.new),
    ],
  );

  testWidgets("sans prix annuel ni essai : ni choix annuel, ni lien d'essai", (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const PlanSelectionPage(),
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(_HostedRepository()),
      ],
    );
    expect(find.text('Basique'), findsOneWidget);
    expect(find.text("Jusqu'à 10 collaborateurs"), findsOneWidget);
    expect(find.text('Annuel'), findsNothing);
    expect(find.textContaining('Essayer gratuitement'), findsNothing);
  });

  testWidgets('page hébergée : montant sur le bouton, aucune saisie de carte', (
    WidgetTester tester,
  ) async {
    await payment(tester, _HostedRepository());
    expect(find.textContaining('page sécurisée'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, _payLabel))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('aucun prestataire : paiement impossible, dit clairement', (
    WidgetTester tester,
  ) async {
    await payment(
      tester,
      _HostedRepository(methods: const <PaymentMethodType>[]),
    );
    expect(
      find.text("Le paiement en ligne n'est pas encore ouvert."),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('changement programmé : rien à payer', (
    WidgetTester tester,
  ) async {
    await payment(tester, _HostedRepository(kind: CheckoutKind.scheduled));
    expect(find.textContaining('7 février 2027'), findsOneWidget);
    expect(find.textContaining('Période payée'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Programmer le changement'),
      findsOneWidget,
    );
  });

  testWidgets("création d'entreprise : compte propriétaire et devise du pays", (
    WidgetTester tester,
  ) async {
    final _NoHeadcountRepository repo = _NoHeadcountRepository();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pumpRouter(
      tester,
      (WidgetRef _) => GoRouter(
        routes: <RouteBase>[
          GoRoute(path: '/', builder: (_, _) => const CreateCompanyPage()),
          GoRoute(
            path: AppRoutes.plansPath,
            builder: (_, _) => const Text('formules'),
          ),
        ],
      ),
      [companyRepositoryProvider.overrideWithValue(repo)],
    );
    expect(find.text('Nombre de collaborateurs'), findsNothing);
    final Finder fields = find.byType(EditableText);
    const List<String> values = <String>[
      'Atelier',
      'Awa',
      'Koffi',
      'awa@demo.test',
      'trop-court',
    ];
    for (int i = 0; i < values.length; i++) {
      await tester.enterText(fields.at(i), values[i]);
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Continuer'));
    await tester.pumpAndSettle();
    expect(repo.created, isNull); // mot de passe trop faible

    await tester.enterText(fields.at(4), 'Motdepasse-2026');
    await tester.tap(find.widgetWithText(FilledButton, 'Continuer'));
    await tester.pumpAndSettle();
    expect(repo.created, isNull); // pays pas encore choisi

    final Finder country = find.text('Choisissez un pays');
    await tester.ensureVisible(country);
    await tester.pumpAndSettle();
    await tester.tap(country, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Togo').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('formules'), findsOneWidget);
    expect(repo.created?.countryCode, 'TG');
    expect(repo.created?.currency, 'XOF');
    expect(repo.created?.owner.email, 'awa@demo.test');
    expect(repo.created?.owner.lastName, 'Koffi');
    expect(repo.created?.headcountRangeId, isNull);
  });

  testWidgets("invitation par lien : le lien est affiché une fois", (
    WidgetTester tester,
  ) async {
    final FakeInvitationRepository repo = FakeInvitationRepository();
    await pumpApp(
      tester,
      const InviteTeamPage(),
      overrides: [invitationRepositoryProvider.overrideWithValue(repo)],
    );
    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Kossi');
    await tester.enterText(fields.at(1), 'Mensah');
    await tester.enterText(fields.at(2), 'kossi@demo.test');
    await tester.tap(find.text('Créer un lien à partager'));
    await tester.pumpAndSettle();
    expect(find.text('https://app.test/activate?token=abc'), findsOneWidget);
    expect(find.text('Étape 3 sur 3'), findsOneWidget);
    expect(find.text('Ce champ est obligatoire.'), findsNothing);
    expect(repo.invited.single.firstName, 'Kossi');
    expect(repo.invited.single.asLink, isTrue);
  });

  testWidgets('accueil sans données serveur : aucune valeur inventée', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, const Scaffold(body: HomePage()));
    expect(find.textContaining('Bonjour'), findsOneWidget);
    expect(find.text('Cette semaine'), findsNothing);
  });

  group("ouverture de l'application", () {
    Future<void> start(WidgetTester tester, FakeAuthRepository auth) =>
        _pumpRouter(tester, (WidgetRef ref) => ref.watch(appRouterProvider), [
          authRepositoryProvider.overrideWithValue(auth),
        ]);

    testWidgets("session conservée → accueil ; sinon → bienvenue", (
      WidgetTester tester,
    ) async {
      await start(
        tester,
        FakeAuthRepository()
          ..restored = const AppSession(
            userId: 'u1',
            displayName: 'Awa K.',
            firstName: 'Awa',
          ),
      );
      expect(find.textContaining('Bonjour, Awa'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await start(tester, FakeAuthRepository());
      expect(find.text("J'ai déjà un compte"), findsOneWidget);
    });

    testWidgets(
      'déconnexion : retour à la bienvenue, même si le serveur tarde',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await start(
          tester,
          _SlowSignOut()
            ..restored = const AppSession(
              userId: 'u1',
              displayName: 'Awa K.',
              firstName: 'Awa',
              permissions: <String>{'subscriptions.manage'},
            ),
        );
        await tester.tap(find.text('Réglages'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Se déconnecter'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
        for (int i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text("J'ai déjà un compte"), findsOneWidget);
      },
    );

    testWidgets('hors ligne : réessayer, sans perdre la session', (
      WidgetTester tester,
    ) async {
      await start(
        tester,
        FakeAuthRepository(failure: const AppFailure(AppFailureType.network)),
      );
      expect(find.text('Connexion impossible'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}

final RegExp _pay = RegExp(r'^Payer 9.840');
String get _payLabel =>
    (find.textContaining(_pay).evaluate().first.widget as Text).data!;
