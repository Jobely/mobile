import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _hr = <String>{
  AppPermissions.employeesView,
  AppPermissions.employeesArchive,
  AppPermissions.organizationManage,
  AppPermissions.leaveView,
  AppPermissions.leaveReview,
  AppPermissions.leaveManageTypes,
  AppPermissions.leaveAdjustBalance,
};

final int _year = DateTime.now().year - 1;

/// Serveur fictif : Kossi a 34 jours, Marc 32, Paul 10.
class _Server {
  final Map<String, (String, String, double)> people =
      <String, (String, String, double)>{
        'm1': ('Kossi', 'Mensah', 34),
        'm2': ('Marc', 'Dupont', 32),
        'm3': ('Paul', 'Adjei', 10),
      };
  bool archived = false;
  int pendingRequests = 0;
  int futureAbsences = 0;
  List<JsonMap>? balances = <JsonMap>[
    <String, dynamic>{'typeId': 'paid', 'name': 'Congé payé', 'days': 11.5},
  ];
  (int, JsonMap)? refusal;

  JsonMap get _employee => <String, dynamic>{
    'id': 'm1',
    'firstName': 'Kossi',
    'lastName': 'Mensah',
    'hasAccount': true,
    'status': archived ? 'archived' : 'active',
    'leftOn': archived ? '2026-12-15' : null,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method != 'GET' && refusal != null) return refusal!;
    if (path.startsWith('/leave/year-end/')) {
      if (r.method == 'POST') {
        final JsonMap body = jsonDecode(r.body) as JsonMap;
        final double keep = (body['keepDays'] as num).toDouble();
        for (final String id in (body['employeeIds'] as List<dynamic>).cast()) {
          final (String, String, double) p = people[id]!;
          people[id] = (p.$1, p.$2, keep);
        }
      }
      final double? keep = double.tryParse(
        r.url.queryParameters['keepDays'] ?? '',
      );
      return (
        200,
        <String, dynamic>{
          'year': int.parse(path.split('/').last),
          'types': <JsonMap>[
            <String, dynamic>{
              'id': 'paid',
              'name': 'Congé payé',
              'ended': path.endsWith('$_year'),
              'employees': <JsonMap>[
                for (final MapEntry<String, (String, String, double)> e
                    in people.entries)
                  <String, dynamic>{
                    'id': e.key,
                    'firstName': e.value.$1,
                    'lastName': e.value.$2,
                    'days': e.value.$3,
                    'excess': keep == null || e.value.$3 <= keep
                        ? 0
                        : e.value.$3 - keep,
                  },
              ],
            },
          ],
        },
      );
    }
    if (path == '/employees/m1/archive') archived = true;
    if (path == '/employees/m1/restore') archived = false;
    if (path == '/employees/m1/departure') {
      return (
        200,
        <String, dynamic>{
          'leftOn': r.url.queryParameters['leftOn'] ?? '2026-12-15',
          'pendingRequests': pendingRequests,
          'futureAbsences': futureAbsences,
          'balances': balances,
        },
      );
    }
    if (path == '/employees') {
      final bool former = r.url.queryParameters['status'] == 'archived';
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[if (former == archived) _employee],
          'nextCursor': null,
        },
      );
    }
    if (path.startsWith('/employees/m1')) return (200, _employee);
    if (path == '/leave/requests') {
      return (200, <String, dynamic>{'items': <JsonMap>[]});
    }
    if (path == '/leave/balances') {
      return (
        200,
        <String, dynamic>{
          'employeeId': 'm1',
          'canAdjust': true,
          'balances': <JsonMap>[
            <String, dynamic>{
              'typeId': 'paid',
              'name': 'Congé payé',
              'days': 11.5,
              'pendingDays': 0,
              'daysPerMonth': 2.5,
            },
          ],
          'movements': <JsonMap>[
            <String, dynamic>{
              'id': 'v1',
              'type': 'departure',
              'typeName': 'Congé payé',
              'days': 1.5,
              'date': '2026-12-15',
              'reason': null,
              'by': 'Amina Koffi',
            },
          ],
        },
      );
    }
    return (404, <String, dynamic>{'code': 'employee_not_found'});
  });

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

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<AppButton>(
          find.byWidgetPredicate(
            (Widget w) => w is AppButton && w.label == label,
          ),
        )
        .onPressed !=
    null;

void main() {
  final String yearEnd = '/leave/year-end/$_year';

  testWidgets("fin d'année : tout est reporté tant que rien n'est décidé", (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.yearEndPath);
    expect(find.textContaining('tous reportés'), findsOneWidget);
    expect(find.text('34 jours'), findsOneWidget);
    expect(find.text('Retirer ces jours'), findsNothing);
    await tester.enterText(_field('Jours gardés au plus'), '40');
    await tester.pump();
    await _tap(tester, 'Voir qui dépasse');
    expect(find.text('Personne ne dépasse ce maximum.'), findsOneWidget);
    expect(s.api.calls, isNot(contains('POST $yearEnd')));
  });

  testWidgets('limiter : une personne épargnée, motif et confirmation', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.yearEndPath);
    await tester.enterText(_field('Jours gardés au plus'), '30');
    await tester.pump();
    await _tap(tester, 'Voir qui dépasse');
    expect(find.text('34 jours au 31 décembre · −4 jours'), findsOneWidget);
    expect(find.text('Paul Adjei'), findsNothing);
    await _tap(tester, 'Marc Dupont');
    expect(_enabled(tester, 'Retirer ces jours'), isFalse); // sans motif
    await tester.enterText(
      _field('Motif (visible par le collaborateur)'),
      'Report limité',
    );
    await tester.enterText(_field('Jours gardés au plus'), '20');
    await tester.pump();
    expect(_enabled(tester, 'Retirer ces jours'), isFalse); // à recalculer
    await tester.enterText(_field('Jours gardés au plus'), '30');
    await tester.pump();
    await _tap(tester, 'Retirer ces jours');
    expect(find.text('Retirer 4 jours ?'), findsOneWidget);
    expect(s.api.calls, isNot(contains('POST $yearEnd')));
    await _tap(tester, 'Retirer ces jours');
    expect(s.sent('POST $yearEnd'), <String, dynamic>{
      'typeId': 'paid',
      'keepDays': 30,
      'employeeIds': <String>['m1'],
      'reason': 'Report limité',
    });
    expect(find.text('30 jours'), findsOneWidget);
    expect(find.text('32 jours'), findsOneWidget);
  });

  testWidgets('année en cours : consultable, rien à retirer', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server(), AppRoutes.yearEndPath);
    await tester.tap(find.byTooltip('Année suivante'));
    await tester.pumpAndSettle();
    expect(find.textContaining("n'est pas terminée"), findsOneWidget);
    expect(find.text('Voir qui dépasse'), findsNothing);
  });

  testWidgets('départ : effets montrés avant, date choisie, puis fiche', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..pendingRequests = 1
      ..futureAbsences = 2;
    await _open(tester, s, AppRoutes.employeeLocation('m1'));
    await _tap(tester, 'Enregistrer un départ');
    expect(find.textContaining("Une demande d'absence en"), findsOneWidget);
    expect(find.textContaining('2 absences prévues'), findsOneWidget);
    expect(find.text('11,5 jours'), findsOneWidget);
    expect(find.textContaining('Jobely ne paie pas'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left).last);
    await tester.pumpAndSettle();
    await _tap(tester, '10');
    await _tap(tester, 'OK');
    await _tap(tester, 'Enregistrer le départ');
    expect(s.api.calls, isNot(contains('POST /employees/m1/archive')));
    await _tap(tester, 'Enregistrer le départ');
    expect(
      s.sent('POST /employees/m1/archive')['leftOn'] as String,
      endsWith('-10'),
    );
    expect(find.textContaining('Fiche conservée'), findsOneWidget);
    expect(find.text("Groupes et chefs d'équipe"), findsNothing);
    expect(find.text('Enregistrer un départ'), findsNothing);
  });

  testWidgets('départ refusé : expliqué ; soldes absents si non autorisés', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..balances = null
      ..refusal = (403, <String, dynamic>{'code': 'cannot_archive_self'});
    await _open(tester, s, AppRoutes.departureLocation('m1'));
    expect(find.text('Solde de congés au départ'), findsNothing);
    await _tap(tester, 'Enregistrer le départ');
    await _tap(tester, 'Enregistrer le départ');
    expect(find.textContaining('votre propre départ'), findsOneWidget);
  });

  testWidgets('ancien collaborateur : retrouvé, solde, puis réintégré', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..archived = true;
    await _open(tester, s, AppRoutes.membersPath);
    expect(find.text('Kossi Mensah'), findsNothing);
    await _tap(tester, 'Anciens collaborateurs');
    await _tap(tester, 'Kossi Mensah');
    await _tap(tester, 'Congés et absences');
    expect(find.text('Solde au départ'), findsOneWidget);
    expect(find.text('Corriger le solde'), findsOneWidget);
    expect(find.text('Enregistrer une absence'), findsNothing);
    await _tap(tester, 'Retour');
    await _tap(tester, 'Réintégrer');
    await _tap(tester, 'Réintégrer');
    expect(s.archived, isFalse);
    expect(find.textContaining('Fiche conservée'), findsNothing);
    expect(find.text('Enregistrer un départ'), findsOneWidget);
  });

  testWidgets('réservé à qui en a le droit', (WidgetTester tester) async {
    const Set<String> manager = <String>{
      AppPermissions.employeesView,
      AppPermissions.leaveReview,
    };
    final _Server s = _Server();
    await _open(
      tester,
      s,
      AppRoutes.employeeLocation('m1'),
      permissions: manager,
    );
    expect(find.text('Enregistrer un départ'), findsNothing);
    await _open(tester, s, AppRoutes.yearEndPath, permissions: manager);
    await _open(
      tester,
      s,
      AppRoutes.departureLocation('m1'),
      permissions: manager,
    );
    expect(s.api.calls, isNot(contains('GET $yearEnd')));
    expect(s.api.calls, isNot(contains('GET /employees/m1/departure')));
  });
}
