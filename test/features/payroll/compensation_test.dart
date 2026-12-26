import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _payroll = <String>{
  AppPermissions.employeesView,
  AppPermissions.payrollEstimateView,
  AppPermissions.compensationConfigure,
};

const Set<String> _owner = <String>{..._payroll, AppPermissions.rolesAssign};

const String _pay = '/payroll/compensations/m1';
final String _page = AppRoutes.memberCompensationLocation('m1');

/// Serveur fictif : Kossi a un salaire, avec une augmentation déjà décidée.
class _Server {
  _Server({this.asksPassword = false});

  bool asksPassword;
  bool canEdit = true;
  String currency = 'XOF';
  List<String> hrHolders = <String>[];
  (int, JsonMap)? refusal;
  late List<JsonMap> items = <JsonMap>[_salary];

  static JsonMap _version(String amount, String from, {String? reason}) =>
      <String, dynamic>{
        'amount': amount,
        'effectiveFrom': from,
        'reason': reason,
        'recordedAt': '2026-01-01T08:00:00.000Z',
        'by': 'Awa Koffi',
      };

  static final JsonMap _salary = <String, dynamic>{
    'id': 'c1',
    'type': 'monthly_salary',
    'label': null,
    'currency': 'XOF',
    'hoursBased': false,
    'startsOn': '2026-01-01',
    'endedOn': null,
    'neverApplied': false,
    'current': _version('150000', '2026-01-01'),
    'history': <JsonMap>[
      _version('175000', '2099-02-01', reason: 'Augmentation'),
      _version('150000', '2026-01-01'),
    ],
  };

  static JsonMap volunteer = <String, dynamic>{
    'id': 'c2',
    'type': 'volunteer',
    'label': null,
    'currency': null,
    'hoursBased': false,
    'startsOn': '2026-01-01',
    'endedOn': null,
    'neverApplied': false,
    'current': <String, dynamic>{'amount': null, 'effectiveFrom': '2026-01-01'},
    'history': <JsonMap>[
      <String, dynamic>{'amount': null, 'effectiveFrom': '2026-01-01'},
    ],
  };

  static const JsonMap _kossi = <String, dynamic>{
    'id': 'm1',
    'firstName': 'Kossi',
    'lastName': 'Mensah',
    'jobTitle': 'Maçon',
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/auth/confirm-password') {
      final JsonMap body = jsonDecode(r.body) as JsonMap;
      if (body['password'] != 'le-bon') {
        return (400, <String, dynamic>{'code': 'current_password_invalid'});
      }
      asksPassword = false;
      return (204, null);
    }
    if (r.method != 'GET') {
      if (asksPassword) {
        return (
          403,
          <String, dynamic>{'code': 'password_confirmation_required'},
        );
      }
      if (refusal != null) return refusal!;
    }
    if (path == '/roles' || path == '/roles/employees/m1') {
      if (r.method == 'PUT') {
        hrHolders = ((jsonDecode(r.body) as JsonMap)['roles'] as List<dynamic>)
            .cast<String>();
      }
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            for (final (String code, String name) in <(String, String)>[
              ('hr_manager', 'Responsable RH'),
              ('payroll_manager', 'Responsable paie'),
              ('finance_manager', 'Responsable finance'),
            ])
              <String, dynamic>{
                'id': code,
                'code': code,
                'name': name,
                'builtIn': true,
                'active': true,
                'rights': <String>[],
                'extent': 'company',
                'holders': <JsonMap>[
                  if (hrHolders.contains(code))
                    <String, dynamic>{..._kossi, 'groups': <JsonMap>[]},
                ],
              },
          ],
        },
      );
    }
    if (path == '/payroll/compensations') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            <String, dynamic>{
              ..._kossi,
              'types': <String>['monthly_salary'],
            },
            <String, dynamic>{
              'id': 'm2',
              'firstName': 'Sara',
              'lastName': 'Bio',
              'types': <String>['volunteer'],
            },
            <String, dynamic>{
              'id': 'm3',
              'firstName': 'Paul',
              'lastName': 'Adjei',
              'types': <String>[],
            },
          ],
        },
      );
    }
    if (path.startsWith(_pay)) {
      return (
        200,
        <String, dynamic>{
          'employee': _kossi,
          'canEdit': canEdit,
          'currency': currency,
          'items': items,
        },
      );
    }
    if (path.startsWith('/employees/m1')) {
      return (
        200,
        <String, dynamic>{..._kossi, 'hasAccount': true, 'status': 'active'},
      );
    }
    return (404, <String, dynamic>{'code': 'employee_not_found'});
  });

  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;

  int count(String call) => api.calls.where((String c) => c == call).length;
}

Future<void> _open(
  WidgetTester tester,
  _Server server,
  String location, {
  Set<String> permissions = _payroll,
}) => openApp(tester, server.api, location, permissions: permissions);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (Widget w) => w is AppTextField && w.label == label,
  ),
  matching: find.byType(TextFormField),
);

/// Texte affiché, espaces insécables compris.
Finder _shows(String text) => find.byWidgetPredicate(
  (Widget w) =>
      w is Text && (w.data ?? '').replaceAll(RegExp(r'\s'), ' ').contains(text),
);

Future<void> _choose(WidgetTester tester, String type) async {
  await _tap(tester, 'Salaire mensuel');
  await _tap(tester, type);
}

void main() {
  test('montant : espaces et virgule acceptés, tout le reste refusé', () {
    expect(parseAmount('150 000', decimals: 0), '150000');
    expect(parseAmount('150\u202f000', decimals: 0), '150000');
    expect(parseAmount('12,5', decimals: 2), '12.5');
    for (final String bad in <String>[
      '', '0', '0,00', '-5', '1e5', '1.234,50', '12,345', 'abc', //
      "1; drop table payroll", '99999999999',
    ]) {
      expect(parseAmount(bad, decimals: 2), isNull, reason: bad);
    }
    expect(parseAmount('12,5', decimals: 0), isNull); // pas de centimes en CFA
    expect(AppFormatters.decimalDigits('XOF'), 0);
    expect(AppFormatters.decimalDigits('EUR'), 2);
  });

  testWidgets('liste : façon de payer sans montant, rien imposé', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server(), AppRoutes.compensationsPath);
    expect(find.text('Salaire mensuel'), findsOneWidget);
    expect(find.text('Bénévole'), findsOneWidget);
    expect(find.text('À définir, si besoin'), findsOneWidget);
    expect(_shows('F CFA'), findsNothing);
  });

  testWidgets('fiche : montant, augmentation à venir, historique', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server(), _page);
    expect(_shows('150 000 F CFA par mois'), findsOneWidget);
    expect(_shows('175 000 F CFA par mois à partir du'), findsOneWidget);
    await _tap(tester, 'Historique (2)');
    expect(_shows('Augmentation'), findsOneWidget);
    expect(_shows('Awa Koffi'), findsNWidgets(2));
  });

  testWidgets('nouveau salaire : mot de passe faux, puis bon', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(asksPassword: true)..items = <JsonMap>[];
    await _open(tester, s, _page);
    expect(find.text('Aucune rémunération'), findsOneWidget);
    await _tap(tester, 'Ajouter une rémunération');
    await tester.enterText(_field('Montant (F CFA)'), '1500000');
    await tester.pump();
    expect(_shows('1 500 000 F CFA par mois'), findsOneWidget); // relecture
    await _tap(tester, 'Enregistrer');
    expect(find.text('Confirmez votre mot de passe'), findsOneWidget);

    final Finder password = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(password, 'faux');
    await _tap(tester, 'Confirmer');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(s.count('POST $_pay'), 1);
    await tester.enterText(password, 'le-bon');
    await _tap(tester, 'Confirmer');

    expect(find.byType(AlertDialog), findsNothing);
    expect(s.count('POST $_pay'), 2);
    expect(s.sent('POST $_pay'), <String, dynamic>{
      'type': 'monthly_salary',
      'amount': '1500000',
      'effectiveFrom': '${DateTime.now().toIso8601String().substring(0, 7)}-01',
    });
    expect(find.text('Aucune rémunération'), findsOneWidget); // fiche rouverte
  });

  testWidgets("renoncer au mot de passe n'enregistre rien", (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(asksPassword: true);
    await _open(tester, s, AppRoutes.newCompensationLocation('m1'));
    await tester.enterText(_field('Montant (F CFA)'), '1000');
    await _tap(tester, 'Enregistrer');
    await _tap(tester, 'Annuler');
    expect(s.count('POST $_pay'), 1);
    expect(
      find.text('Confirmez votre mot de passe pour continuer.'),
      findsOneWidget,
    );
    expect(find.text('1000'), findsOneWidget); // la saisie reste
  });

  testWidgets('bénévole : aucun montant demandé ni envoyé', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newCompensationLocation('m1'));
    await tester.enterText(_field('Montant (F CFA)'), '5000');
    await _choose(tester, 'Bénévole');
    expect(_field('Montant (F CFA)'), findsNothing);
    await _tap(tester, 'Enregistrer');
    expect(s.sent('POST $_pay').keys, <String>['type', 'effectiveFrom']);
    expect(s.sent('POST $_pay')['type'], 'volunteer');
  });

  testWidgets('montant refusé avant envoi', (WidgetTester tester) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newCompensationLocation('m1'));
    await _tap(tester, 'Enregistrer');
    await tester.enterText(_field('Montant (F CFA)'), '12,50');
    await _tap(tester, 'Enregistrer');
    expect(s.count('POST $_pay'), 0);
  });

  testWidgets("changer le montant garde l'ancien et la date choisie", (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, _page);
    await _tap(tester, 'Changer le montant');
    expect(find.text("Façon d'être payé"), findsNothing);
    await tester.enterText(_field('Montant (F CFA)'), '200 000');
    await tester.enterText(_field('Motif (facultatif)'), 'Promotion');
    await _tap(tester, 'Enregistrer');
    final JsonMap body = s.sent('POST $_pay/c1/changes');
    expect(body['amount'], '200000');
    expect(body['reason'], 'Promotion');
  });

  testWidgets('arrêter, ou annuler une saisie faite par erreur', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..items = <JsonMap>[_Server.volunteer]
      ..refusal = (409, <String, dynamic>{'code': 'compensation_ended'});
    await _open(tester, s, _page);
    expect(find.text('Changer le montant'), findsNothing); // bénévole
    await _tap(tester, 'Arrêter');
    await _tap(tester, 'Arrêter');
    expect(s.sent('POST $_pay/c2/end').keys, <String>['endedOn']);
    expect(find.textContaining('ajoutez-en une nouvelle'), findsOneWidget);
    s.refusal = null;
    await _tap(tester, 'Arrêter');
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await _tap(tester, 'Annuler cette saisie');
    expect(s.sent('POST $_pay/c2/end'), isEmpty);
  });

  testWidgets('sa propre rémunération : visible, jamais modifiable', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server()..canEdit = false, _page);
    expect(_shows('150 000 F CFA par mois'), findsOneWidget);
    expect(find.textContaining("fixée par quelqu'un d'autre"), findsOneWidget);
    expect(find.text('Changer le montant'), findsNothing);
    expect(find.text('Arrêter'), findsNothing);
    expect(find.text('Ajouter une rémunération'), findsNothing);
  });

  testWidgets('sans droit : aucun appel, aucune entrée sur la fiche', (
    WidgetTester tester,
  ) async {
    const Set<String> hr = <String>{AppPermissions.employeesView};
    for (final String path in <String>[
      AppRoutes.compensationsPath,
      _page,
      AppRoutes.newCompensationLocation('m1'),
      AppRoutes.employeeRolesLocation('m1'),
    ]) {
      final _Server s = _Server();
      await _open(tester, s, path, permissions: hr);
      expect(
        s.api.calls.where(
          (String c) => c.contains('payroll') || c.contains('roles'),
        ),
        isEmpty,
        reason: path,
      );
    }
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.employeeLocation('m1'), permissions: hr);
    expect(find.text('Accès restreint'), findsOneWidget);
    expect(find.text('Responsabilités'), findsNothing);
  });

  testWidgets('nommer un responsable RH depuis la fiche', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(
      tester,
      s,
      AppRoutes.employeeLocation('m1'),
      permissions: _owner,
    );
    await _tap(tester, 'Responsabilités');
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate(
          (Widget w) => w is AppToggleRow && w.label == 'Responsable RH',
        ),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PUT /roles/employees/m1'), <String, dynamic>{
      'roles': <String>['hr_manager'],
      'groupRoles': <JsonMap>[],
    });
    await _open(tester, s, AppRoutes.rolesPath, permissions: _owner);
    expect(find.text('Kossi Mensah'), findsOneWidget);
    expect(find.text('Personne pour le moment'), findsNWidgets(2));
  });

  testWidgets('responsabilité refusée : le motif est affiché', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..refusal = (409, <String, dynamic>{'code': 'owner_has_all_rights'});
    await _open(
      tester,
      s,
      AppRoutes.employeeRolesLocation('m1'),
      permissions: _owner,
    );
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await _tap(tester, 'Enregistrer');
    expect(
      find.text('Le propriétaire a déjà tous les droits.'),
      findsOneWidget,
    );
  });
}
