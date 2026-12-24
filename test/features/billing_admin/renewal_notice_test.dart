import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/billing_admin/data/unconfigured_billing_repository.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/billing_admin/presentation/widgets/renewal_notice.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/pages/payment_method_page.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

import '../../helpers/fakes_lot1.dart';

class _Billing extends UnconfiguredBillingAdminRepository {
  _Billing({this.status = SubscriptionStatus.active, this.due = true});

  final SubscriptionStatus status;
  bool due;
  AppFailure? failure;
  int reads = 0;

  @override
  Future<SubscriptionOverview> loadSubscription() async {
    reads++;
    if (failure != null) throw failure!;
    return SubscriptionOverview(
      planName: 'Startup',
      status: status,
      cycle: BillingCycle.monthly,
      nextDate: DateTime(2027, 1, 4),
      renewalDue: due,
      seatsUsed: 3,
      invoices: const <Invoice>[],
    );
  }
}

class _Payments extends FakeSubscriptionRepository {
  _Payments({this.methods = const <PaymentMethodType>[.mobileMoney]});

  final List<PaymentMethodType> methods;
  AppFailure? quoteFailure;
  AppFailure? payFailure;
  VoidCallback? onPaid;
  final List<PaymentRequest> paid = <PaymentRequest>[];

  @override
  Future<CheckoutQuote> prepareRenewal() async {
    if (quoteFailure != null) throw quoteFailure!;
    return CheckoutQuote(
      planId: 'p2',
      planName: 'Startup',
      cycle: BillingCycle.monthly,
      amount: const Money(minorUnits: 19680, currency: 'XOF'),
      renewalDate: DateTime(2027, 2, 4),
      availableMethods: methods,
      hostedPage: true,
      isRenewal: true,
    );
  }

  @override
  Future<PaymentReceipt> pay(PaymentRequest request) async {
    paid.add(request);
    if (payFailure != null) throw payFailure!;
    onPaid?.call();
    return super.pay(request);
  }
}

Future<void> _pump(WidgetTester tester, _Billing billing, _Payments payments) =>
    tester
        .pumpWidget(
          ProviderScope(
            overrides: [
              billingAdminRepositoryProvider.overrideWithValue(billing),
              subscriptionRepositoryProvider.overrideWithValue(payments),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light(),
              locale: const Locale('fr'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: GoRouter(
                routes: <RouteBase>[
                  GoRoute(
                    path: '/',
                    builder: (_, _) => const Scaffold(body: RenewalNotice()),
                  ),
                  GoRoute(
                    path: AppRoutes.paymentProcessingPath,
                    builder: (_, _) => const Text('paiement en cours'),
                  ),
                  GoRoute(
                    path: AppRoutes.paymentMethodPath,
                    builder: (_, _) => const PaymentMethodPage(),
                  ),
                ],
              ),
            ),
          ),
        )
        .then((_) => tester.pumpAndSettle());

void main() {
  final Finder button = find.byType(FilledButton);
  final Finder amount = find.textContaining(RegExp(r'^Renouveler pour 19.680'));

  testWidgets('un seul geste : le paiement du renouvellement démarre', (
    WidgetTester tester,
  ) async {
    final _Payments payments = _Payments();
    await _pump(tester, _Billing(), payments);
    expect(find.textContaining('se termine le 4 janvier 2027'), findsOneWidget);
    expect(amount, findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('paiement en cours'), findsOneWidget);
    expect(payments.paid.single.quote.isRenewal, isTrue);
    expect(payments.paid.single.method, PaymentMethodType.mobileMoney);
  });

  testWidgets(
    '« Réessayer » après un échec rouvre le devis du renouvellement',
    (WidgetTester tester) async {
      final _Payments payments = _Payments()
        ..payFailure = const AppFailure(AppFailureType.paymentDeclined);
      await _pump(tester, _Billing(), payments);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(
        find.text('paiement en cours'),
      );
      final ProviderContainer container = ProviderScope.containerOf(context);
      expect(
        checkoutGuard(
          AppRoutes.paymentMethodPath,
          selection: container.read(planSelectionProvider),
          trial: null,
          receipt: null,
        ),
        isNull,
      );
      context.go(AppRoutes.paymentMethodPath);
      await tester.pumpAndSettle();
      expect(find.textContaining('Startup'), findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      expect(payments.paid, hasLength(2));
      expect(payments.paid.last.quote.isRenewal, isTrue);
    },
  );

  testWidgets('rien à renouveler, ou lecture impossible : aucun bandeau', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _Billing(due: false), _Payments());
    expect(button, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _pump(
      tester,
      _Billing()..failure = const AppFailure(AppFailureType.network),
      _Payments(),
    );
    expect(button, findsNothing);
  });

  testWidgets('période dépassée : la date de blocage est annoncée', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _Billing(status: SubscriptionStatus.grace),
      _Payments(),
    );
    expect(find.textContaining('avant le 4 janvier 2027'), findsOneWidget);
    expect(amount, findsOneWidget);
  });

  testWidgets('aucun prestataire : dit clairement, bouton inactif', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _Billing(),
      _Payments(methods: const <PaymentMethodType>[]),
    );
    expect(find.textContaining("n'est pas encore ouvert"), findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
  });

  testWidgets('devis indisponible : erreur affichée, puis nouvel essai', (
    WidgetTester tester,
  ) async {
    final _Payments payments = _Payments()
      ..quoteFailure = const AppFailure(AppFailureType.network);
    await _pump(tester, _Billing(), payments);
    expect(find.text('Renouveler'), findsOneWidget);
    payments.quoteFailure = null;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(payments.paid, isEmpty);
    expect(amount, findsOneWidget);
  });

  testWidgets('retour depuis un e-mail : le bandeau apparaît sans redémarrer', (
    WidgetTester tester,
  ) async {
    final _Billing billing = _Billing(due: false);
    await _pump(tester, billing, _Payments());
    expect(button, findsNothing);
    billing.due = true;
    for (final AppLifecycleState s in const <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(amount, findsOneWidget);
  });

  testWidgets('paiement confirmé : le bandeau disparaît', (
    WidgetTester tester,
  ) async {
    final _Billing billing = _Billing();
    final _Payments payments = _Payments()..onPaid = () => billing.due = false;
    await _pump(tester, billing, payments);
    final BuildContext context = tester.element(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(context.mounted, isFalse);
    tester.element(find.text('paiement en cours')).go('/');
    await tester.pumpAndSettle();
    expect(button, findsNothing);
  });
}
