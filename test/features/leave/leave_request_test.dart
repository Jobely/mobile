import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _employee = <String>{
  AppPermissions.leaveView,
  AppPermissions.leaveRequest,
};
const Set<String> _manager = <String>{
  AppPermissions.employeesView,
  AppPermissions.leaveView,
  AppPermissions.leaveReview,
};

JsonMap _request([JsonMap changes = const <String, dynamic>{}]) =>
    <String, dynamic>{
      'id': 'r1',
      'employee': <String, dynamic>{
        'id': 'm1',
        'firstName': 'Kossi',
        'lastName': 'Mensah',
      },
      'typeName': 'Permission',
      'start': '2027-01-04',
      'startHalf': false,
      'end': '2027-01-05',
      'endHalf': true,
      'days': 1.5,
      'status': 'pending',
      'declared': false,
      'comment': 'Mariage de ma sœur',
      'own': false,
      'canDecide': false,
      'canWithdraw': false,
      'canCancel': false,
      'advice': null,
      ...changes,
    };

class _Server {
  JsonMap request = _request();
  JsonMap preview = <String, dynamic>{
    'days': 1,
    'immediate': false,
    'balance': null,
    'issues': <JsonMap>[],
  };
  (int, JsonMap)? refusal;

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/leave/requests/preview') return (200, preview);
    if (r.method != 'GET') {
      if (refusal != null) return refusal!;
      final String action = path.split('/').last;
      final String? status = switch (action) {
        'approve' => 'approved',
        'reject' => 'rejected',
        'cancel' => request['canWithdraw'] == true ? 'withdrawn' : 'canceled',
        _ => null,
      };
      if (status != null) {
        request = <String, dynamic>{
          ...request,
          'status': status,
          'canDecide': false,
          'canWithdraw': false,
          'canCancel': false,
          'advice': null,
        };
      }
      return (200, request);
    }
    final bool pending = request['status'] == 'pending';
    return (
      200,
      switch (path) {
        '/leave/types' => <String, dynamic>{
          'items': <JsonMap>[
            <String, dynamic>{
              'id': 'permission',
              'name': 'Permission',
              'needsApproval': true,
            },
            <String, dynamic>{
              'id': 'sick',
              'name': 'Maladie',
              'needsApproval': false,
            },
          ],
        },
        '/leave/todo' => <String, dynamic>{'toReview': pending ? 1 : 0},
        '/leave/absences' => <String, dynamic>{
          'items': <JsonMap>[if (request['status'] == 'approved') request],
        },
        '/leave/requests/review' => <String, dynamic>{
          'items': <JsonMap>[if (pending) request],
        },
        '/leave/requests' => <String, dynamic>{
          'items': <JsonMap>[request],
        },
        '/leave/requests/r1' => <String, dynamic>{
          ...request,
          'history': <JsonMap>[
            <String, dynamic>{
              'type': 'submitted',
              'at': '2026-12-20T09:00:00.000Z',
              'by': 'Kossi Mensah',
              'comment': 'Mariage de ma sœur',
            },
          ],
        },
        '/leave/balances' => <String, dynamic>{
          'employeeId': 'm1',
          'canAdjust': false,
          'balances': <JsonMap>[],
          'movements': <JsonMap>[],
        },
        '/employees/m1' => <String, dynamic>{
          'id': 'm1',
          'firstName': 'Kossi',
          'lastName': 'Mensah',
        },
        '/time-entries' => <String, dynamic>{
          'declaredMinutes': 0,
          'items': <JsonMap>[],
        },
        _ => <String, dynamic>{},
      },
    );
  });

  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;
}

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

Future<void> _chooseType(WidgetTester tester, String name) async {
  await tester.tap(find.byType(AppDropdown<String>));
  await tester.pumpAndSettle();
  await _tap(tester, name);
}

/// Jour du mois prochain ; le second champ s'ouvre déjà sur ce mois.
Future<void> _chooseDay(
  WidgetTester tester, {
  required int field,
  required int day,
  bool nextMonth = false,
}) async {
  await tester.tap(find.byIcon(Icons.calendar_today_outlined).at(field));
  await tester.pumpAndSettle();
  if (nextMonth) {
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
  }
  await _tap(tester, '$day');
  await _tap(tester, 'OK');
}

String _nextMonth(int day) {
  final DateTime now = DateTime.now();
  return DateTime.utc(
    now.year,
    now.month + 1,
    day,
  ).toIso8601String().substring(0, 10);
}

void main() {
  testWidgets('demander une matinée : un seul choix de date, avertissements', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..preview = <String, dynamic>{
        'days': 0.5,
        'immediate': false,
        'balance': <String, dynamic>{'current': 1, 'pending': 1, 'after': -0.5},
        'issues': <JsonMap>[
          <String, dynamic>{'code': 'balance_insufficient', 'blocking': false},
        ],
      };
    await openApp(
      tester,
      server.api,
      AppRoutes.requestLeavePath,
      permissions: _employee,
    );
    expect(_enabled(tester, 'Envoyer la demande'), isFalse);
    await _chooseType(tester, 'Permission');
    await _chooseDay(tester, field: 0, day: 15, nextMonth: true);
    await _tap(tester, 'Matin');
    expect(find.text('0,5 jour'), findsOneWidget);
    expect(find.text('−0,5 jour'), findsOneWidget);
    expect(find.textContaining('ne couvre pas toute'), findsOneWidget);
    expect(find.textContaining('propriétaire décidera'), findsOneWidget);
    await _tap(tester, 'Envoyer la demande');
    expect(server.sent('POST /leave/requests'), <String, dynamic>{
      'typeId': 'permission',
      'start': _nextMonth(15),
      'end': _nextMonth(15),
      'startHalf': false,
      'endHalf': true,
    });
    expect(find.text('Mes absences'), findsOneWidget);
  });

  testWidgets('plusieurs jours : changer une date efface les demi-journées', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await openApp(
      tester,
      server.api,
      AppRoutes.requestLeavePath,
      permissions: _employee,
    );
    await _chooseType(tester, 'Permission');
    await _chooseDay(tester, field: 0, day: 12, nextMonth: true);
    await _chooseDay(tester, field: 1, day: 14);
    await _tap(tester, "Commence l'après-midi");
    expect(
      server.sent('POST /leave/requests/preview'),
      containsPair('startHalf', true),
    );
    await _chooseDay(tester, field: 1, day: 15);
    expect(server.sent('POST /leave/requests/preview'), <String, dynamic>{
      'typeId': 'permission',
      'start': _nextMonth(12),
      'end': _nextMonth(15),
      'startHalf': false,
      'endHalf': false,
    });
  });

  testWidgets('envoi impossible quand le serveur annonce un refus', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..preview = <String, dynamic>{
        'days': 1,
        'immediate': false,
        'balance': null,
        'issues': <JsonMap>[
          <String, dynamic>{'code': 'overlap', 'blocking': true},
        ],
      };
    await openApp(
      tester,
      server.api,
      AppRoutes.requestLeavePath,
      permissions: _employee,
    );
    await _chooseType(tester, 'Permission');
    await _chooseDay(tester, field: 0, day: 15, nextMonth: true);
    expect(find.text('Une absence existe déjà à ces dates.'), findsOneWidget);
    expect(_enabled(tester, 'Envoyer la demande'), isFalse);
  });

  testWidgets('maladie : simple déclaration, message sans détail médical', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..preview = <String, dynamic>{
        'days': 1,
        'immediate': true,
        'balance': null,
        'issues': <JsonMap>[],
      };
    await openApp(
      tester,
      server.api,
      AppRoutes.requestLeavePath,
      permissions: _employee,
    );
    await _chooseType(tester, 'Maladie');
    await _chooseDay(tester, field: 0, day: 15, nextMonth: true);
    expect(find.textContaining('sans accord à attendre'), findsOneWidget);
    expect(find.textContaining('détail médical'), findsOneWidget);
    await _tap(tester, "Enregistrer l'absence");
    expect(server.api.calls, contains('POST /leave/requests'));
  });

  testWidgets('saisir pour un collaborateur : motif obligatoire', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..preview = <String, dynamic>{
        'days': 1,
        'immediate': true,
        'balance': null,
        'issues': <JsonMap>[],
      };
    await openApp(
      tester,
      server.api,
      AppRoutes.memberLeaveLocation('m1'),
      permissions: _manager,
    );
    expect(find.text('Permission'), findsOneWidget);
    expect(server.api.calls, isNot(contains('GET /leave/balances')));
    await _tap(tester, 'Enregistrer une absence');
    expect(find.text('Kossi Mensah'), findsOneWidget);
    await _chooseType(tester, 'Maladie');
    await _chooseDay(tester, field: 0, day: 15, nextMonth: true);
    await _tap(tester, "Enregistrer l'absence");
    expect(server.api.calls, isNot(contains('POST /leave/requests')));
    await tester.enterText(
      _field('Motif (visible par le collaborateur)'),
      'A prévenu par téléphone',
    );
    await _tap(tester, "Enregistrer l'absence");
    final JsonMap sent = server.sent('POST /leave/requests');
    expect(sent['employeeId'], 'm1');
    expect(sent['comment'], 'A prévenu par téléphone');
  });

  testWidgets('décider : avertissements, type masqué, puis accord', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{
        'typeName': null,
        'canDecide': true,
        'advice': <String, dynamic>{
          'balanceInsufficient': true,
          'hoursDeclared': false,
          'monthClosed': true,
          'absentCount': 2,
          'absent': <JsonMap>[
            <String, dynamic>{
              'firstName': 'Marc',
              'lastName': 'Dupont',
              'start': '2027-01-04',
              'end': '2027-01-04',
              'pending': true,
            },
          ],
        },
      });
    await openApp(
      tester,
      server.api,
      AppRoutes.teamLeavePath,
      permissions: _manager,
    );
    expect(find.text('1 demande en attente'), findsOneWidget);
    expect(find.textContaining('2 collègues absents'), findsOneWidget);
    expect(find.textContaining('Marc Dupont'), findsOneWidget);
    expect(find.textContaining('et 1 autre'), findsOneWidget);
    expect(find.textContaining('déjà clôturées'), findsOneWidget);
    expect(find.textContaining('ne couvre pas toute'), findsOneWidget);
    await _tap(tester, 'Kossi Mensah');
    expect(
      find.text('Le type de cette absence est confidentiel.'),
      findsOneWidget,
    );
    expect(find.text("Type d'absence"), findsNothing);
    await _tap(tester, 'Accorder');
    expect(server.api.calls, contains('POST /leave/requests/r1/approve'));
    expect(find.text('Accordée'), findsOneWidget);
    expect(find.text('Accorder'), findsNothing);
  });

  testWidgets('refuser demande un motif', (WidgetTester tester) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{'canDecide': true});
    await openApp(
      tester,
      server.api,
      AppRoutes.teamLeavePath,
      permissions: _manager,
    );
    await _tap(tester, 'Refuser');
    await _tap(tester, 'Refuser'); // sans motif : inactif
    expect(server.api.calls, isNot(contains('POST /leave/requests/r1/reject')));
    await tester.enterText(find.byType(TextFormField).last, 'Inventaire');
    await tester.pump();
    await _tap(tester, 'Refuser');
    expect(server.sent('POST /leave/requests/r1/reject'), <String, dynamic>{
      'reason': 'Inventaire',
    });
    expect(find.text('Aucune demande en attente'), findsOneWidget);
  });

  testWidgets("demande déjà traitée ailleurs : l'écran l'explique", (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{'canDecide': true})
      ..refusal = (409, <String, dynamic>{'code': 'leave_not_actionable'});
    await openApp(
      tester,
      server.api,
      AppRoutes.leaveRequestLocation('r1'),
      permissions: _manager,
    );
    final int before = server.api.calls
        .where((String c) => c == 'GET /leave/requests/r1')
        .length;
    await _tap(tester, 'Accorder');
    expect(find.textContaining("vient d'être traitée"), findsOneWidget);
    expect(
      server.api.calls
          .where((String c) => c == 'GET /leave/requests/r1')
          .length,
      greaterThan(before),
    );
  });

  testWidgets('retirer sa demande : sans motif', (WidgetTester tester) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{'own': true, 'canWithdraw': true});
    await openApp(
      tester,
      server.api,
      AppRoutes.leaveRequestLocation('r1'),
      permissions: _employee,
    );
    expect(find.text("jusqu'à midi"), findsOneWidget);
    expect(find.text('Accorder'), findsNothing);
    await _tap(tester, 'Retirer ma demande');
    expect(server.sent('POST /leave/requests/r1/cancel'), isEmpty);
    expect(find.text('Retirée'), findsOneWidget);
  });

  testWidgets("absence accordée : le chef d'équipe annule avec un motif", (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{
        'status': 'approved',
        'canCancel': true,
      });
    await openApp(
      tester,
      server.api,
      AppRoutes.leaveRequestLocation('r1'),
      permissions: _manager,
    );
    await _tap(tester, 'Annuler cette absence');
    await tester.enterText(find.byType(TextFormField).last, 'Reportée');
    await tester.pump();
    await _tap(tester, 'Annuler cette absence');
    expect(server.sent('POST /leave/requests/r1/cancel'), <String, dynamic>{
      'reason': 'Reportée',
    });
    expect(find.text('Annulée'), findsOneWidget);
  });

  testWidgets('son congé accordé : à qui demander une annulation', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..request = _request(<String, dynamic>{
        'status': 'approved',
        'own': true,
      });
    await openApp(
      tester,
      server.api,
      AppRoutes.leaveRequestLocation('r1'),
      permissions: _employee,
    );
    expect(find.text('Annuler cette absence'), findsNothing);
    expect(find.textContaining('adressez-vous'), findsOneWidget);
  });

  testWidgets('accueil : demandes à traiter, pour qui décide seulement', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await openApp(
      tester,
      server.api,
      AppRoutes.homePath,
      permissions: _manager,
    );
    expect(find.text("1 demande d'absence à traiter"), findsOneWidget);

    final _Server other = _Server();
    await openApp(
      tester,
      other.api,
      AppRoutes.homePath,
      permissions: _employee,
    );
    expect(find.text("1 demande d'absence à traiter"), findsNothing);
    expect(other.api.calls, isNot(contains('GET /leave/todo')));
  });
}
