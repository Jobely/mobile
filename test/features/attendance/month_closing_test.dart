import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _closer = <String>{
  AppPermissions.employeesView,
  AppPermissions.attendanceView,
  AppPermissions.attendanceReview,
  AppPermissions.attendanceClosePeriod,
};

final DateTime _now = DateTime.now();

String _month(int offset) {
  final DateTime m = DateTime(_now.year, _now.month + offset);
  return '${m.year}-${m.month.toString().padLeft(2, '0')}';
}

/// Serveur fictif : le mois précédent, avec Kossi et Paul (sans heures).
class _Server {
  int pendingCount = 0;
  int pendingAbsences = 0;
  bool absencesChanged = false;
  bool closed = false;
  bool owner = true;
  List<JsonMap> history = <JsonMap>[];
  (int, JsonMap)? refusal;
  Map<String, String>? memberQuery;

  JsonMap _summary(String month) {
    final bool ended = month != _month(0);
    return <String, dynamic>{
      'month': month,
      'status': closed ? 'closed' : 'open',
      'ended': ended,
      'canClose': !closed && ended && pendingCount == 0,
      'canReopen': closed && owner,
      'totalMinutes': 9120,
      'pendingCount': pendingCount,
      'pendingAbsences': pendingAbsences,
      'absencesChanged': absencesChanged,
      'employees': <JsonMap>[
        <String, dynamic>{
          'id': 'm1',
          'firstName': 'Kossi',
          'lastName': 'Mensah',
          'minutes': 9120,
          'pending': pendingCount,
          'absences': <JsonMap>[],
        },
        <String, dynamic>{
          'id': 'm3',
          'firstName': 'Paul',
          'lastName': 'Adjei',
          'minutes': 0,
          'pending': 0,
          'absences': <JsonMap>[
            <String, dynamic>{
              'typeName': 'Congé payé',
              'isPaid': true,
              'days': 2.5,
            },
            <String, dynamic>{'typeName': null, 'isPaid': true, 'days': 1},
          ],
        },
      ],
      'pending': <JsonMap>[
        if (pendingCount > 0)
          <String, dynamic>{
            'id': 'e1',
            'date': '$month-03',
            'status': 'disputed',
            'employee': <String, dynamic>{
              'id': 'm1',
              'firstName': 'Kossi',
              'lastName': 'Mensah',
            },
          },
      ],
      'history': history,
    };
  }

  void _add(String type, [String? comment]) => history.add(<String, dynamic>{
    'type': type,
    'at': '2026-12-01T08:00:00.000Z',
    'by': 'Amina Koffi',
    'comment': comment,
  });

  late final FakeApi api = FakeApi((http.Request r) async {
    final List<String> path = r.url.pathSegments;
    if (r.url.path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.url.path == '/time-entries') {
      memberQuery = r.url.queryParameters;
      return (
        200,
        <String, dynamic>{'declaredMinutes': 0, 'items': <JsonMap>[]},
      );
    }
    if (path.first != 'time-periods') {
      return (
        200,
        <String, dynamic>{'total': 0, 'items': <JsonMap>[], 'nextCursor': null},
      );
    }
    if (r.method == 'POST') {
      if (refusal != null) return refusal!;
      closed = path.last == 'close';
      _add(
        closed ? 'closed' : 'reopened',
        (jsonDecode(r.body) as JsonMap)['reason'] as String?,
      );
    }
    return (200, _summary(path[1]));
  });
}

Future<void> _open(WidgetTester tester, _Server server) => openApp(
  tester,
  server.api,
  AppRoutes.monthClosingPath,
  permissions: _closer,
);

Finder _button(String label) => find.widgetWithText(FilledButton, label);

void main() {
  testWidgets('absences : jours par type, demandes en attente, sans bloquer', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..pendingAbsences = 2;
    await _open(tester, s);
    expect(
      find.text(
        'Aucune heure déclarée\nCongé payé · 2,5 jours\nAbsence · 1 jour',
      ),
      findsOneWidget,
    );
    expect(find.textContaining("2 demandes d'absence"), findsOneWidget);
    await tester.tap(_button('Clôturer le mois'));
    await tester.pumpAndSettle();
    expect(find.textContaining("2 demandes d'absence"), findsNWidgets(2));
    await tester.tap(_button('Clôturer'));
    await tester.pumpAndSettle();
    expect(s.closed, isTrue);
  });

  testWidgets('absence changée après la clôture : signalée', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server()
        ..closed = true
        ..absencesChanged = true,
    );
    expect(find.textContaining('ont changé depuis la clôture'), findsOneWidget);
  });

  testWidgets('heures à confirmer : montrées, et clôture impossible', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..pendingCount = 3;
    await _open(tester, s);
    expect(s.api.calls, contains('GET /time-periods/${_month(-1)}'));
    expect(find.text('À confirmer avant de clôturer'), findsOneWidget);
    expect(find.text('Contestée'), findsOneWidget);
    expect(find.text('Et 2 autres déclarations.'), findsOneWidget);
    await tester.tap(find.text('Clôturer le mois'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('clôturer : prévient des oublis, demande confirmation', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final String path = '/time-periods/${_month(-1)}/close';
    await _open(tester, s);
    expect(find.textContaining('Aucune heure déclarée'), findsOneWidget);
    await tester.tap(find.text('Clôturer le mois'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining("Un collaborateur n'a déclaré aucune heure."),
      findsOneWidget,
    );
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(s.api.calls, isNot(contains('POST $path')));

    await tester.tap(find.text('Clôturer le mois'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Clôturer'));
    await tester.pumpAndSettle();
    expect(s.api.calls, contains('POST $path'));
    expect(find.text('Clôturé'), findsNWidgets(2)); // état et historique
    expect(find.text('Clôturer le mois'), findsNothing);
  });

  testWidgets('rouvrir : motif obligatoire, gardé dans l’historique', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..closed = true;
    await _open(tester, s);
    await tester.tap(find.text('Rouvrir le mois'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rouvrir le mois').last); // sans motif : inactif
    await tester.pumpAndSettle();
    expect(s.closed, isTrue);
    await tester.enterText(find.byType(TextFormField), 'Oubli');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rouvrir le mois').last);
    await tester.pumpAndSettle();
    expect(s.closed, isFalse);
    expect(find.textContaining('« Oubli »'), findsOneWidget);
    expect(find.text('Clôturer le mois'), findsOneWidget);
  });

  testWidgets('RH : mois clôturé sans bouton de réouverture', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server()
        ..closed = true
        ..owner = false,
    );
    expect(find.text('Rouvrir le mois'), findsNothing);
    expect(
      find.text('Seul le propriétaire peut rouvrir ce mois.'),
      findsOneWidget,
    );
  });

  testWidgets('mois en cours : expliqué, pas de mois à venir', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s);
    await tester.tap(find.byTooltip('Mois suivant'));
    await tester.pumpAndSettle();
    expect(s.api.calls.last, 'GET /time-periods/${_month(0)}');
    expect(find.textContaining("Ce mois n'est pas terminé"), findsOneWidget);
    await tester.tap(find.byTooltip('Mois suivant'));
    await tester.pumpAndSettle();
    expect(s.api.calls, isNot(contains('GET /time-periods/${_month(1)}')));
  });

  testWidgets('heures arrivées entre-temps : refus clair, écran rechargé', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s);
    s
      ..refusal = (409, <String, dynamic>{'code': 'period_has_pending'})
      ..pendingCount = 1;
    await tester.tap(find.text('Clôturer le mois'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Clôturer'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Il reste des heures à confirmer'),
      findsOneWidget,
    );
    expect(find.text('À confirmer avant de clôturer'), findsOneWidget);
  });

  testWidgets('un collaborateur ouvre tout son mois', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s);
    await tester.tap(find.text('Paul Adjei'));
    await tester.pumpAndSettle();
    final DateTime end = DateTime(_now.year, _now.month, 0);
    expect(s.memberQuery, <String, String>{
      'employeeId': 'm3',
      'from': '${_month(-1)}-01',
      'to': '${_month(-1)}-${end.day}',
    });
    expect(find.text('Paul Adjei'), findsOneWidget);
    expect(find.text('Aucune heure déclarée'), findsOneWidget);
    expect(find.text('Déclarer des heures'), findsOneWidget);
  });

  testWidgets('entrée dans Équipe selon la permission', (
    WidgetTester tester,
  ) async {
    await openApp(
      tester,
      _Server().api,
      AppRoutes.teamPath,
      permissions: _closer,
    );
    expect(find.text('Clôture du mois'), findsOneWidget);
  });

  testWidgets('sans la permission : ni entrée, ni écran', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final Set<String> chief = <String>{..._closer}
      ..remove(AppPermissions.attendanceClosePeriod);
    await openApp(tester, s.api, AppRoutes.teamPath, permissions: chief);
    expect(find.text('Clôture du mois'), findsNothing);
  });
}
