import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _hr = <String>{
  AppPermissions.employeesView,
  AppPermissions.leaveView,
  AppPermissions.leaveManageTypes,
  AppPermissions.leaveAdjustBalance,
};

JsonMap _type(String id, String name, JsonMap changes) => <String, dynamic>{
  'id': id,
  'name': name,
  'isPaid': true,
  'requiresBalance': false,
  'needsApproval': true,
  'overdraw': 'warn',
  'daysPerMonth': null,
  'maxDaysBack': 0,
  'isConfidential': true,
  'isActive': true,
  ...changes,
};

class _Server {
  bool canAdjust = true;
  double balance = -1.5;
  (int, JsonMap)? refusal;
  final List<JsonMap> holidays = <JsonMap>[];
  JsonMap settings = <String, dynamic>{
    'workingDays': <int>[1, 2, 3, 4, 5, 6],
    'types': <JsonMap>[
      _type('paid', 'Congé payé', <String, dynamic>{
        'requiresBalance': true,
        'daysPerMonth': 2.5,
      }),
      _type('sick', 'Maladie', <String, dynamic>{
        'needsApproval': false,
        'maxDaysBack': 45,
      }),
      _type('old', 'Ancien', <String, dynamic>{'isActive': false}),
    ],
  };

  JsonMap _account(String id) => <String, dynamic>{
    'employeeId': id,
    'canAdjust': canAdjust,
    'balances': <JsonMap>[
      <String, dynamic>{
        'typeId': 'paid',
        'name': 'Congé payé',
        'days': balance,
        'pendingDays': 3,
        'daysPerMonth': 2.5,
      },
    ],
    'movements': <JsonMap>[
      <String, dynamic>{
        'id': 'v2',
        'type': 'accrual',
        'typeName': 'Congé payé',
        'days': 2.5,
        'date': '2026-11-30',
        'reason': null,
        'by': null,
      },
      <String, dynamic>{
        'id': 'v1',
        'type': 'adjustment',
        'typeName': 'Congé payé',
        'days': -4,
        'date': '2026-11-02',
        'reason': 'Solde de départ',
        'by': 'Amina Koffi',
      },
    ],
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method != 'GET' && refusal != null) return refusal!;
    if (path == '/leave/balances/adjust') {
      balance += (jsonDecode(r.body) as JsonMap)['days'] as num;
      return (200, _account('m1'));
    }
    if (path == '/leave/balances') {
      return (200, _account(r.url.queryParameters['employeeId'] ?? 'me'));
    }
    if (path == '/leave/requests') {
      return (200, <String, dynamic>{'items': <JsonMap>[]});
    }
    if (path == '/employees/m1') {
      return (
        200,
        <String, dynamic>{
          'id': 'm1',
          'firstName': 'Kossi',
          'lastName': 'Mensah',
        },
      );
    }
    if (path.startsWith('/leave/holidays')) {
      if (r.method == 'POST') {
        holidays.add(<String, dynamic>{
          'id': 'h1',
          ...jsonDecode(r.body) as JsonMap,
        });
      }
      if (r.method == 'DELETE') {
        holidays.clear();
        return (204, null);
      }
      return (200, <String, dynamic>{'items': holidays});
    }
    if (path.startsWith('/leave/')) {
      if (r.method == 'PUT') {
        settings = <String, dynamic>{
          ...settings,
          ...jsonDecode(r.body) as JsonMap,
        };
      }
      return (200, settings);
    }
    return (404, <String, dynamic>{'code': 'employee_not_found'});
  });

  /// Corps du dernier envoi sur cette adresse.
  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;
}

Future<void> _open(
  WidgetTester tester,
  _Server server,
  String location, {
  Set<String> permissions = _hr,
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

void main() {
  test('jours saisis : virgule ou point, centième au plus', () {
    expect(parseDays('2,5', max: 31), 2.5);
    expect(parseDays(' 12 ', max: 31), 12);
    for (final String bad in <String>['', '0', '-1', '32', '2,555', 'deux']) {
      expect(parseDays(bad, max: 31), isNull, reason: bad);
    }
  });

  testWidgets('mes congés : solde négatif, mouvements et motif', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(
      tester,
      server,
      AppRoutes.leavePath,
      permissions: <String>{
        AppPermissions.leaveView,
        AppPermissions.leaveRequest,
      },
    );
    expect(find.text('−1,5 jour'), findsOneWidget);
    expect(
      find.text("3 jours en attente d'accord · 2,5 jours par mois"),
      findsOneWidget,
    );
    expect(find.text('+2,5 jours'), findsOneWidget);
    expect(find.text('−4 jours'), findsOneWidget);
    expect(find.textContaining('Solde de départ'), findsOneWidget);
    expect(find.textContaining('Amina Koffi'), findsOneWidget);
    expect(find.text('Nouvelle absence'), findsOneWidget);
    expect(find.text('Corriger le solde'), findsNothing);
  });

  testWidgets('corriger un solde : retirer des jours, avec motif', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()..balance = 12;
    await _open(tester, server, AppRoutes.memberLeaveLocation('m1'));
    await _tap(tester, 'Corriger le solde');
    await _tap(tester, 'Retirer');
    await tester.enterText(_field('Nombre de jours'), '2,5');
    await tester.pump();
    await _tap(tester, 'Enregistrer'); // sans motif : inactif
    expect(server.api.calls, isNot(contains('POST /leave/balances/adjust')));
    await tester.enterText(
      _field('Motif (visible par le collaborateur)'),
      'Congés pris',
    );
    await tester.pump();
    await _tap(tester, 'Enregistrer');
    expect(server.sent('POST /leave/balances/adjust'), <String, dynamic>{
      'employeeId': 'm1',
      'typeId': 'paid',
      'days': -2.5,
      'reason': 'Congés pris',
    });
    expect(find.text('9,5 jours'), findsOneWidget);
  });

  testWidgets('sans droit sur ce solde : aucune correction proposée', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server()..canAdjust = false,
      AppRoutes.memberLeaveLocation('m1'),
    );
    expect(find.text('Mouvements du solde'), findsOneWidget);
    expect(find.text('Corriger le solde'), findsNothing);
  });

  testWidgets('organisation : types résumés, jours décomptés modifiables', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(tester, server, AppRoutes.leaveSettingsPath);
    expect(find.text('Avec accord · 2,5 jours par mois'), findsOneWidget);
    expect(find.text('Simple déclaration'), findsOneWidget);
    expect(find.text('Désactivé'), findsOneWidget);
    await _tap(tester, 'samedi');
    expect(server.sent('PUT /leave/settings'), <String, dynamic>{
      'workingDays': <int>[1, 2, 3, 4, 5],
    });
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'samedi'))
          .selected,
      isFalse,
    );
  });

  testWidgets('régler un type : seul le changement est envoyé', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(tester, server, AppRoutes.leaveTypeLocation('paid'));
    expect(find.text('2,5'), findsOneWidget);
    await _tap(tester, 'Refuser si le solde est insuffisant');
    await tester.enterText(_field('Jours acquis par mois'), '40');
    await _tap(tester, 'Enregistrer');
    expect(find.textContaining('nombre de jours valide'), findsOneWidget);
    await tester.enterText(_field('Jours acquis par mois'), '');
    await _tap(tester, 'Enregistrer');
    expect(server.sent('PATCH /leave/types/paid'), <String, dynamic>{
      'overdraw': 'block',
      'daysPerMonth': null,
    });
    expect(find.text('Organisation des congés'), findsOneWidget);
  });

  testWidgets('un délai choisi hors de la liste est conservé', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(tester, server, AppRoutes.leaveTypeLocation('sick'));
    expect(find.text("Jusqu'à 45 jours en arrière"), findsOneWidget);
    await _tap(tester, 'Enregistrer');
    expect(
      server.api.calls.where((String c) => c.startsWith('PATCH')),
      isEmpty,
    );
  });

  testWidgets('créer un type ; nom déjà pris expliqué', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..refusal = (409, <String, dynamic>{'code': 'leave_type_name_taken'});
    await _open(
      tester,
      server,
      AppRoutes.leaveTypeLocation(AppRoutes.newLeaveType),
    );
    expect(find.text('Proposer ce type'), findsNothing);
    await _tap(tester, 'Enregistrer');
    expect(server.api.calls, isNot(contains('POST /leave/types')));
    await tester.enterText(_field('Nom'), 'Examen');
    await _tap(tester, 'Enregistrer');
    expect(find.textContaining('porte déjà ce nom'), findsOneWidget);
    server.refusal = null;
    await _tap(tester, 'Enregistrer');
    expect(server.sent('POST /leave/types'), <String, dynamic>{
      'name': 'Examen',
      'isPaid': true,
      'requiresBalance': false,
      'needsApproval': true,
      'overdraw': 'warn',
      'daysPerMonth': null,
      'maxDaysBack': 0,
      'isConfidential': false,
    });
  });

  testWidgets('jours fériés : ajouter une autre année, puis supprimer', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    final int next = DateTime.now().year + 1;
    await _open(tester, server, AppRoutes.holidaysPath);
    expect(find.textContaining('Aucun jour férié'), findsOneWidget);
    await tester.tap(find.byTooltip('Année suivante'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Ajouter un jour férié');
    await tester.enterText(_field('Nom'), 'Jour test');
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    await _tap(tester, '15');
    await _tap(tester, 'OK');
    await _tap(tester, 'Enregistrer');
    expect(server.sent('POST /leave/holidays'), <String, dynamic>{
      'date': '$next-01-15',
      'name': 'Jour test',
      'halfDay': false,
    });
    expect(find.text('Jour test'), findsOneWidget);
    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Supprimer');
    expect(server.api.calls, contains('DELETE /leave/holidays/h1'));
    expect(find.text('Jour test'), findsNothing);
  });

  testWidgets('réservé à qui organise les congés', (WidgetTester tester) async {
    final _Server server = _Server();
    await _open(
      tester,
      server,
      AppRoutes.leaveSettingsPath,
      permissions: <String>{AppPermissions.leaveView},
    );
    expect(server.api.calls, isNot(contains('GET /leave/settings')));
    expect(find.text("Types d'absence"), findsNothing);
  });
}
