import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/authentication/data/api_auth_repository.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/companies/data/api_company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/legal/data/api_legal_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/subscriptions/data/api_subscription_repository.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/support/data/api_support_repository.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/team_invitations/data/api_invitation_repository.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';

import '../../helpers/fake_api.dart';

Matcher _fails(AppFailureType type) =>
    throwsA(isA<AppFailure>().having((AppFailure f) => f.type, 'type', type));

const JsonMap _me = <String, dynamic>{
  'user': <String, dynamic>{'id': 'u1', 'email': 'awa@demo.test'},
  'company': <String, dynamic>{'id': 'c1', 'displayName': 'Atelier'},
  'employee': <String, dynamic>{
    'firstName': 'Awa',
    'lastName': 'Koffi',
    'jobTitle': null,
  },
  'subscriptionActive': true,
  'permissions': <String>['employees.view', 'subscriptions.manage'],
};

/// Répond par chemin ; toute route imprévue échoue.
FakeApi _api(
  Map<String, Object? Function(JsonMap body)> routes, {
  String? token = 'r0',
}) => FakeApi((http.Request r) async {
  if (r.url.path == '/auth/refresh') return (200, FakeApi.session(1));
  final Object? Function(JsonMap)? route = routes['${r.method} ${r.url.path}'];
  if (route == null) return (404, <String, dynamic>{'code': 'not_found'});
  final Object? result = route(
    r.body.isEmpty ? <String, dynamic>{} : jsonDecode(r.body) as JsonMap,
  );
  return result is (int, String)
      ? (result.$1, <String, dynamic>{'code': result.$2})
      : (200, result);
}, refreshToken: token);

JsonMap _plan(
  String id, {
  String? month,
  String? year,
  Object? limit = 10,
}) => <String, dynamic>{
  'id': id,
  'name': 'Formule $id',
  'description': null,
  'isCurrent': id == 'p1',
  'entitlements': <String, dynamic>{'max_employees': limit},
  'prices': <JsonMap>[
    if (month != null)
      <String, dynamic>{
        'interval': 'month',
        'currency': 'XOF',
        'amount': month,
      },
    if (year != null)
      <String, dynamic>{'interval': 'year', 'currency': 'XOF', 'amount': year},
  ],
};

JsonMap _invoice({String status = 'open', String? lastPayment}) =>
    <String, dynamic>{
      'id': 'i1',
      'status': status,
      'plan': 'Basique',
      'interval': 'month',
      'currency': 'XOF',
      'total': '9840',
      'periodEnd': '2027-02-07T00:00:00.000Z',
      'lastPayment': lastPayment,
    };

final CheckoutQuote _quote = CheckoutQuote(
  planId: 'p1',
  planName: 'Basique',
  cycle: BillingCycle.monthly,
  amount: const Money(minorUnits: 9840, currency: 'XOF'),
  renewalDate: DateTime(2027, 2, 7),
  availableMethods: const <PaymentMethodType>[PaymentMethodType.mobileMoney],
  hostedPage: true,
);

void main() {
  group('comptes', () {
    test("l'inscription envoie le propriétaire et ouvre la session", () async {
      JsonMap? sent;
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'POST /auth/register-company': (JsonMap b) {
          sent = b;
          return FakeApi.session(7);
        },
        'GET /me': (_) => _me,
      }, token: null);
      final AppSession session = await ApiCompanyRepository(api.client)
          .createCompany(
            const CompanyDraft(
              name: 'Atelier',
              countryCode: 'TG',
              currency: 'XOF',
              timeZone: 'Africa/Lome',
              owner: OwnerDraft(
                firstName: 'Awa',
                lastName: 'Koffi',
                email: 'awa@demo.test',
                password: 'Motdepasse-2026',
              ),
              legal: (terms: 't3', privacy: 'p6'),
            ),
          );
      expect(sent, <String, dynamic>{
        'legalName': 'Atelier',
        'displayName': 'Atelier',
        'countryCode': 'TG',
        'currency': 'XOF',
        'timezone': 'Africa/Lome',
        'ownerFirstName': 'Awa',
        'ownerLastName': 'Koffi',
        'email': 'awa@demo.test',
        'password': 'Motdepasse-2026',
        'termsVersion': 't3',
        'privacyPolicyVersion': 'p6',
      });
      expect(api.tokens.value, 'r7');
      expect(session.displayName, 'Awa Koffi');
      expect(session.key, 'c1/u1');
      expect(session.billingRestricted, isFalse);
    });

    test(
      'compte créé mais profil illisible : inviter à se connecter',
      () async {
        final FakeApi api = _api(<String, Object? Function(JsonMap)>{
          'POST /invitations/accept': (_) => FakeApi.session(7),
        }, token: null);
        await expectLater(
          ApiAuthRepository(api.client)
              .activateAccount(token: 't', password: 'p'),
          _fails(AppFailureType.signInAgain),
        );
      },
    );

    test('inscription : les versions des textes viennent du serveur', () async {
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'GET /reference/countries': (_) => <String, dynamic>{
          'items': <JsonMap>[],
        },
        'GET /legal/terms': (_) => <String, dynamic>{'version': 't3'},
        'GET /legal/privacy-policy': (_) => <String, dynamic>{'version': 'p6'},
      }, token: null);
      expect(
        (await ApiCompanyRepository(api.client).loadSetupOptions()).legal,
        (terms: 't3', privacy: 'p6'),
      );
    });

    test('activation : les versions des textes lus sont renvoyées', () async {
      JsonMap? sent;
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'POST /invitations/preview': (_) => <String, dynamic>{
          'companyName': 'Atelier',
          'email': 'kossi@demo.test',
          'accountExists': false,
          'privacyPolicyVersion': 'v2',
          'termsVersion': 't2',
        },
        'POST /invitations/accept': (JsonMap b) {
          sent = b;
          return (409, 'terms_changed');
        },
      }, token: null);
      final ApiAuthRepository repo = ApiAuthRepository(api.client);
      final LegalVersions? legal = (await repo.loadInvitation('t')).legal;
      await expectLater(
        repo.activateAccount(token: 't', password: 'p', legal: legal),
        _fails(AppFailureType.legalTextChanged),
      );
      expect(sent?['privacyPolicyVersion'], 'v2');
      expect(sent?['termsVersion'], 't2');
    });

    test('mot de passe provisoire : signalé, puis remplacé', () async {
      final List<JsonMap> sent = <JsonMap>[];
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'POST /auth/login': (_) => <String, dynamic>{
          'status': 'authenticated',
          ...FakeApi.session(1),
        },
        'GET /me': (_) => <String, dynamic>{
          ..._me,
          'passwordChangeRequired': sent.isEmpty,
        },
        'POST /auth/change-password': (JsonMap b) {
          sent.add(b);
          return null;
        },
      }, token: null);
      final ApiAuthRepository repo = ApiAuthRepository(api.client);
      final AppSession first = (await repo.signIn(
        email: 'a@b.fr',
        password: 'p',
      ) as SignedIn).session;
      expect(first.passwordChangeRequired, isTrue);
      final AppSession next = await repo.changePassword(newPassword: 'Nouveau');
      expect(next.passwordChangeRequired, isFalse);
      await repo.changePassword(newPassword: 'Autre', current: 'Nouveau');
      expect(sent, <JsonMap>[
        <String, dynamic>{'newPassword': 'Nouveau'},
        <String, dynamic>{'currentPassword': 'Nouveau', 'newPassword': 'Autre'},
      ]);
    });

    for (final (int, String, AppFailureType) c
        in <(int, String, AppFailureType)>[
          (
            403,
            'temporary_password_expired',
            AppFailureType.temporaryPasswordExpired,
          ),
          (
            403,
            'password_change_required',
            AppFailureType.passwordChangeRequired,
          ),
          (
            400,
            'current_password_invalid',
            AppFailureType.currentPasswordInvalid,
          ),
        ]) {
      test('code ${c.$2}', () async {
        final FakeApi api = _api(<String, Object? Function(JsonMap)>{
          'POST /auth/login': (_) => (c.$1, c.$2),
        }, token: null);
        await expectLater(
          ApiAuthRepository(api.client).signIn(email: 'a@b.fr', password: 'p'),
          _fails(c.$3),
        );
      });
    }

    test(
      'déconnexion : jeton local effacé même si le serveur échoue',
      () async {
        final FakeApi api = _api(<String, Object? Function(JsonMap)>{
          'POST /auth/logout': (_) => (500, 'panne'),
        });
        await expectLater(
          ApiAuthRepository(api.client).signOut(),
          _fails(AppFailureType.unknown),
        );
        expect(api.tokens.value, isNull);
      },
    );

    test('ouverture : session reprise, absente ou expirée', () async {
      final Map<String, Object? Function(JsonMap)> routes =
          <String, Object? Function(JsonMap)>{'GET /me': (_) => _me};
      expect(
        (await ApiAuthRepository(_api(routes).client).restoreSession())?.userId,
        'u1',
      );
      final FakeApi none = _api(routes, token: null);
      expect(await ApiAuthRepository(none.client).restoreSession(), isNull);
      expect(none.requests, isEmpty);
      final FakeApi expired = FakeApi((http.Request r) async => (401, null));
      expect(await ApiAuthRepository(expired.client).restoreSession(), isNull);
    });
  });

  group('abonnement', () {
    test("formules sans prix masquées ; essai lu sur l'abonnement", () async {
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'GET /subscription/plans': (_) => <String, dynamic>{
          'available': true,
          'trialDays': 14,
          'paymentMethods': <String>['card'],
          'plans': <JsonMap>[
            _plan('p1', month: '9840'),
            _plan('p4', limit: null),
          ],
        },
        'GET /subscription': (_) => <String, dynamic>{
          'state': 'trialing',
          'trialEndsAt': DateTime.now()
              .toUtc()
              .add(const Duration(days: 9))
              .toIso8601String(),
        },
      });
      final PlanCatalog catalog = await ApiSubscriptionRepository(
        api.client,
        openUrl: (_) async => true,
      ).loadPlans();
      expect(catalog.plans.map((SubscriptionPlan p) => p.id), <String>['p1']);
      expect(
        catalog.plans.first.monthlyPrice,
        const Money(minorUnits: 9840, currency: 'XOF'),
      );
      expect(catalog.hasAnnualPrices, isFalse);
      expect(catalog.trialDays, 9);
    });

    test('économie annuelle : calculée, jamais surestimée', () async {
      Future<int?> savings(List<JsonMap> plans) async =>
          (await ApiSubscriptionRepository(
            _api(<String, Object? Function(JsonMap)>{
              'GET /subscription/plans': (_) => <String, dynamic>{
                'available': true,
                'plans': plans,
              },
              'GET /subscription': (_) => <String, dynamic>{'state': 'active'},
            }).client,
            openUrl: (_) async => true,
          ).loadPlans()).annualSavingsPercent;

      final JsonMap ten = _plan('p1', month: '9840', year: '106272');
      expect(await savings(<JsonMap>[ten]), 10);
      final JsonMap five = _plan('p2', month: '100', year: '1140');
      expect(await savings(<JsonMap>[ten, five]), 5);
      // Une offre sans réduction : aucune promesse générale.
      expect(await savings(<JsonMap>[ten, _plan('p3', month: '100')]), isNull);
    });

    test('paiement déjà confirmé : reçu, sans seconde page', () async {
      final List<Uri> opened = <Uri>[];
      Future<PaymentReceipt> pay(String status) =>
          ApiSubscriptionRepository(
            _api(<String, Object? Function(JsonMap)>{
              'POST /subscription/change': (_) => <String, dynamic>{
                'invoice': _invoice(),
              },
              'POST /subscription/invoices/i1/pay': (_) =>
                  (409, 'invoice_not_payable'),
              'GET /subscription/invoices/i1': (_) => _invoice(status: status),
            }).client,
            openUrl: (Uri u) async {
              opened.add(u);
              return true;
            },
          ).pay(
            PaymentRequest(
              quote: _quote,
              method: PaymentMethodType.mobileMoney,
            ),
          );
      expect((await pay('paid')).planName, 'Basique');
      await expectLater(pay('void'), _fails(AppFailureType.planUnavailable));
      expect(opened, isEmpty);
    });

    ({ApiSubscriptionRepository repo, FakeApi api, List<Uri> opened}) paying(
      List<Object?> states,
    ) {
      final List<Uri> opened = <Uri>[];
      int i = 0;
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'POST /subscription/change': (_) => <String, dynamic>{
          'kind': 'start',
          'invoice': _invoice(),
        },
        'POST /subscription/invoices/i1/pay': (_) => <String, dynamic>{
          'url': 'https://pay.test/x',
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(milliseconds: 300))
              .toIso8601String(),
        },
        'POST /subscription/invoices/i1/refresh': (_) =>
            states[i < states.length - 1 ? i++ : i],
      });
      return (
        api: api,
        opened: opened,
        repo: ApiSubscriptionRepository(
          api.client,
          pollInterval: const Duration(milliseconds: 5),
          openUrl: (Uri u) async {
            opened.add(u);
            return true;
          },
        ),
      );
    }

    final PaymentRequest request = PaymentRequest(
      quote: _quote,
      method: PaymentMethodType.mobileMoney,
    );

    test('paiement : page ouverte, attente malgré une coupure, reçu', () async {
      final p = paying(<Object?>[
        _invoice(lastPayment: 'pending'),
        (502, 'payment_provider_unavailable'),
        _invoice(status: 'paid', lastPayment: 'succeeded'),
      ]);
      final PaymentReceipt receipt = await p.repo.pay(request);
      expect(p.opened, <Uri>[Uri.parse('https://pay.test/x')]);
      expect(receipt.amount, const Money(minorUnits: 9840, currency: 'XOF'));
      // Aucune donnée de carte ne quitte l'application.
      expect(
        p.api.requests.map((http.Request r) => r.body).join(),
        isNot(contains('card')),
      );
    });

    test('renouvellement : devis du serveur, puis facture de renouvellement, '
        'même si la formule est retirée de la vente ou changée', () async {
      Future<(CheckoutQuote, FakeApi)> renew(JsonMap? next) async {
        final FakeApi api = _api(<String, Object? Function(JsonMap)>{
          'POST /subscription/quote': (_) => <String, dynamic>{
            'kind': 'renewal',
            'planId': next == null ? 'retiree' : 'p1',
            'interval': 'year',
            'currency': 'XOF',
            'total': '9840',
            'credit': '0',
            'periodStart': '2027-01-04T00:00:00Z',
            'periodEnd': '2028-01-04T00:00:00Z',
          },
          'GET /subscription': (_) => <String, dynamic>{
            'state': 'active',
            'plan': <String, dynamic>{'id': 'retiree', 'name': 'Ancienne'},
            'next': next,
          },
          'GET /subscription/plans': (_) => <String, dynamic>{
            'available': true,
            'paymentMethods': <String>['mobile_money'],
            'plans': <JsonMap>[],
          },
          'POST /subscription/renew': (_) => <String, dynamic>{
            'kind': 'renewal',
            'invoice': _invoice(status: 'paid'),
          },
        });
        final ApiSubscriptionRepository repo = ApiSubscriptionRepository(
          api.client,
          openUrl: (_) async => true,
        );
        final CheckoutQuote quote = await repo.prepareRenewal();
        await repo.pay(
          PaymentRequest(quote: quote, method: PaymentMethodType.mobileMoney),
        );
        return (quote, api);
      }

      final (CheckoutQuote same, FakeApi api) = await renew(null);
      expect(same.planName, 'Ancienne');
      expect(same.cycle, BillingCycle.annual);
      expect(same.amount, const Money(minorUnits: 9840, currency: 'XOF'));
      expect(api.requests.last.url.path, endsWith('/subscription/renew'));
      final (CheckoutQuote changed, _) = await renew(<String, dynamic>{
        'name': 'Basique',
      });
      expect(changed.planName, 'Basique');
    });

    test('paiement refusé, ou jamais confirmé : pas de faux succès', () async {
      await expectLater(
        paying(<Object?>[_invoice(lastPayment: 'failed')]).repo.pay(request),
        _fails(AppFailureType.paymentDeclined),
      );
      await expectLater(
        paying(<Object?>[_invoice(lastPayment: 'pending')]).repo.pay(request),
        _fails(AppFailureType.paymentUnconfirmed),
      );
    });

    test("« Payer plus tard » arrête l'interrogation du serveur", () async {
      final p = paying(<Object?>[_invoice(lastPayment: 'pending')]);
      final Future<void> check = expectLater(
        p.repo.pay(request),
        _fails(AppFailureType.paymentUnconfirmed),
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));
      p.repo.stopWaiting();
      await check;
      final int calls = p.api.requests.length;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(p.api.requests, hasLength(calls));
    });
  });

  group('informations publiques', () {
    test('politique de confidentialité : sans session, bonne langue', () async {
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'GET /legal/privacy-policy': (_) => <String, dynamic>{
          'version': 'v1',
          'lastUpdated': '2026-12-24',
          'summary': 'Résumé',
          'sections': <JsonMap>[
            <String, dynamic>{'title': 'Titre', 'body': 'Texte'},
          ],
        },
      }, token: null);
      final LegalText policy = await ApiLegalRepository(api.client)
          .load(LegalDocument.privacy, const Locale('en'));
      expect(policy.sections.single.title, 'Titre');
      expect(policy.lastUpdated, DateTime(2026, 12, 24));
      expect(api.requests.single.url.queryParameters['lang'], 'en');
      expect(api.requests.single.headers, isNot(contains('authorization')));
    });

    test('contact : message prêt dans la messagerie, texte intact', () async {
      Uri? opened;
      final ApiSupportRepository repo = ApiSupportRepository(
        _api(<String, Object? Function(JsonMap)>{
          'GET /reference/contact': (_) => <String, dynamic>{
            'email': 'contact@demo.test',
          },
        }, token: null).client,
        openUrl: (Uri u) async {
          opened = u;
          return true;
        },
      );
      const String body = 'Bonjour & merci ? 1 + 1\nÀ bientôt';
      await repo.openMessage(
        ContactMessage(
          to: (await repo.loadContactInfo()).email,
          subject: 'Jobely · Offres',
          body: body,
        ),
      );
      expect(opened!.scheme, 'mailto');
      expect(opened!.path, 'contact@demo.test');
      expect(opened!.queryParameters['body'], body);
      expect(opened!.query, isNot(contains('+'))); // « + » serait affiché
    });
  });

  group('invitations', () {
    const InvitationDraft draft = InvitationDraft(
      firstName: 'Kossi',
      lastName: 'Mensah',
      email: 'Kossi@Demo.test',
      roleId: 'employee',
      asLink: true,
    );

    test('crée la fiche puis renvoie le lien', () async {
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'GET /employees': (_) => <String, dynamic>{'items': <JsonMap>[]},
        'POST /employees': (JsonMap b) {
          expect(b['workEmail'], 'kossi@demo.test');
          return <String, dynamic>{'id': 'e1'};
        },
        'POST /employees/e1/invitation': (JsonMap b) {
          expect(b, <String, dynamic>{'delivery': 'link'});
          return <String, dynamic>{'link': 'https://app.test/?token=t'};
        },
      });
      expect(
        await ApiInvitationRepository(api.client).invite(draft),
        'https://app.test/?token=t',
      );
    });

    test('nouvel essai après un envoi raté : pas de fiche en double', () async {
      final FakeApi api = _api(<String, Object? Function(JsonMap)>{
        'GET /employees': (_) => <String, dynamic>{
          'items': <JsonMap>[
            <String, dynamic>{'id': 'e9', 'workEmail': 'autre-kossi@demo.test'},
            <String, dynamic>{'id': 'e1', 'workEmail': 'kossi@demo.test'},
          ],
        },
        'POST /employees/e1/invitation': (_) => <String, dynamic>{'link': 'l'},
      });
      await ApiInvitationRepository(api.client).invite(draft);
      expect(api.calls, isNot(contains('POST /employees')));
    });
  });
}
