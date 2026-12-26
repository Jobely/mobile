import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_stat_tile.dart';
import 'package:jobely/features/team/presentation/widgets/member_hours_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _hr = <String>{
  AppPermissions.employeesView,
  AppPermissions.employeesCreate,
  AppPermissions.attendanceReview,
  AppPermissions.attendanceClosePeriod,
  AppPermissions.leaveReview,
  AppPermissions.leaveManageTypes,
  AppPermissions.payrollEstimateView,
  AppPermissions.projectsManage,
};

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

class _Server {
  _Server({this.people = 4});

  /// Personnes ayant chacune deux déclarations à contrôler.
  final int people;
  bool down = false;
  final Set<String> confirmed = <String>{};

  static const List<(String, String)> names = <(String, String)>[
    ('Kossi', 'Mensah'),
    ('Afi', 'Lawson'),
    ('Marc', 'Dupont'),
    ('Paul', 'Adjei'),
    ('Sara', 'Koffi'),
    ('Yao', 'Amegan'),
    ('Edem', 'Tossou'),
  ];

  static JsonMap _person(int i) => <String, dynamic>{
    'id': 'm$i',
    'firstName': names[i].$1,
    'lastName': names[i].$2,
    'jobTitle': null,
    'hasAccount': true,
  };

  static JsonMap _entry(int i, int n, {String status = 'submitted'}) =>
      <String, dynamic>{
        'id': 'e$i$n',
        'version': 1,
        'status': status,
        'date': '2026-12-2${n + 1}',
        'start': n == 0 ? '08:30' : '22:00',
        'end': n == 0 ? '17:00' : '06:00',
        'endsNextDay': n == 1,
        'breakMinutes': n == 0 ? 60 : 0,
        'durationMinutes': n == 0 ? 450 : 480,
        'cancelled': false,
        'onBehalf': false,
        'own': false,
        'editable': false,
        'canConfirm': true,
        'canContest': status == 'submitted',
        'categories': <JsonMap>[
          <String, dynamic>{'id': 'c0', 'name': 'Livraison'},
        ],
        'employee': _person(i),
        'lastEvent': <String, dynamic>{
          'type': status,
          'by': 'Awa Koffi',
          'comment': status == 'submitted' ? null : 'Pause oubliée ?',
        },
      };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method == 'POST') {
      confirmed.add(path.split('/')[2]);
      return (200, _entry(0, 0));
    }
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    switch (path) {
      case '/time-entries/review':
        if (down) return (500, <String, dynamic>{});
        final bool pending = r.url.queryParameters['state'] == 'pending';
        final List<JsonMap> items = <JsonMap>[
          if (pending)
            for (int i = 0; i < people; i++)
              for (int n = 0; n < 2; n++)
                if (!confirmed.contains('e$i$n')) _entry(i, n),
          if (!pending && people > 0) _entry(3, 0, status: 'disputed'),
        ];
        return (
          200,
          <String, dynamic>{
            'total': items.length,
            'items': items,
            'nextCursor': null,
          },
        );
      case '/leave/todo':
        return (200, <String, dynamic>{'toReview': people > 0 ? 3 : 0});
      case '/leave/absences':
        return (
          200,
          <String, dynamic>{
            'items': <JsonMap>[
              // Aujourd'hui, puis seulement la semaine prochaine.
              for (final (int who, int from) in <(int, int)>[(1, 0), (2, 7)])
                <String, dynamic>{
                  'id': 'l$who',
                  'employee': _person(who),
                  'typeName': 'Congé payé',
                  'start': _iso(today.add(Duration(days: from))),
                  'startHalf': false,
                  'end': _iso(today.add(Duration(days: from + 1))),
                  'endHalf': false,
                  'days': 2,
                  'status': 'approved',
                  'declared': false,
                  'comment': null,
                  'own': false,
                  'canDecide': false,
                  'canWithdraw': false,
                  'canCancel': false,
                },
            ],
          },
        );
      case '/employees':
        return (
          200,
          <String, dynamic>{
            'items': <JsonMap>[
              for (int i = 0; i < names.length; i++) _person(i),
            ],
            'nextCursor': null,
          },
        );
    }
    return (404, <String, dynamic>{});
  });
}

Finder _tile(String label, String value) => find.descendant(
  of: find.widgetWithText(AppStatTile, label),
  matching: find.text(value),
);

/// Tout caractère d'emoji affiché, texte des icônes exclu.
Iterable<String> _emojis(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((Text t) => t.data ?? '')
    .where(RegExp(r'\p{Extended_Pictographic}', unicode: true).hasMatch);

void main() {
  Future<void> open(
    WidgetTester tester,
    _Server s, {
    Set<String> permissions = _hr,
  }) async {
    await openApp(tester, s.api, AppRoutes.teamPath, permissions: permissions);
    // Toute la page à l'écran, outils du bas compris.
    tester.view.physicalSize = const Size(1170, 7500);
    await tester.pumpAndSettle();
  }

  testWidgets('chiffres du jour et outils, sans aucun emoji', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server());
    expect(_tile('Déclarations à contrôler', '8'), findsOneWidget);
    expect(_tile('Absences à traiter', '3'), findsOneWidget);
    expect(_tile("Absents aujourd'hui", '1'), findsOneWidget);
    for (final String tool in <String>[
      'Clôture du mois',
      "Congés de l'équipe",
      'Paie du mois',
      'Rémunérations',
      'Activités',
      'Organisation des congés',
    ]) {
      expect(find.text(tool), findsOneWidget, reason: tool);
    }
    expect(_emojis(tester), isEmpty);
    await tester.tap(find.text('Absences à traiter'));
    await tester.pumpAndSettle();
    expect(find.text('Mon équipe'), findsNothing);
  });

  testWidgets('collaborateurs : les absents du jour en premier', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server());
    expect(find.text('7 personnes'), findsOneWidget);
    expect(
      find.bySemanticsLabel("Afi Lawson, absent aujourd'hui"),
      findsOneWidget,
    );
    // Absent la semaine prochaine seulement.
    expect(find.bySemanticsLabel('Marc Dupont'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Afi')).dx,
      lessThan(tester.getTopLeft(find.text('Kossi')).dx),
    );
    await tester.tap(find.text('Inviter'));
    await tester.pumpAndSettle();
    expect(find.text('Mon équipe'), findsNothing);
  });

  testWidgets('une carte par personne : une seule dépliée à la fois', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server());
    expect(find.byType(MemberHoursCard), findsNWidgets(4));
    expect(find.text('2 déclarations · 15\u00A0h\u00A030'), findsNWidgets(4));
    expect(find.text('Confirmer'), findsNWidgets(2)); // Kossi
    expect(find.text('08:30 – 17:00'), findsOneWidget);
    expect(find.text('22:00 – 06:00 (lendemain)'), findsOneWidget);
    expect(find.text('Livraison'), findsNWidgets(2));

    await tester.tap(find.text('Afi Lawson'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmer'), findsNWidgets(2));
    await tester.tap(find.text('Afi Lawson')); // tout replier
    await tester.pumpAndSettle();
    expect(find.text('Confirmer'), findsNothing);
  });

  testWidgets('une personne traitée laisse la place à la suivante', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(people: 2);
    await open(tester, s);
    for (int i = 0; i < 2; i++) {
      await tester.tap(find.text('Confirmer').first);
      await tester.pumpAndSettle();
    }
    expect(s.confirmed, <String>{'e00', 'e01'});
    expect(find.text('Kossi Mensah'), findsNothing);
    expect(find.text('Confirmer'), findsNWidgets(2)); // celles d'Afi
    expect(_tile('Déclarations à contrôler', '2'), findsOneWidget);
  });

  testWidgets('« En attente » montre les heures renvoyées et leur motif', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server());
    await tester.tap(find.text('En attente (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(MemberHoursCard), findsOneWidget);
    expect(find.text('« Pause oubliée ? »'), findsOneWidget);
    // La tuile ramène aux heures à contrôler.
    await tester.tap(find.text('Déclarations à contrôler'));
    await tester.pumpAndSettle();
    expect(find.byType(MemberHoursCard), findsNWidgets(4));
  });

  testWidgets('cinq personnes, puis les autres à la demande', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server(people: 7));
    expect(find.byType(MemberHoursCard), findsNWidgets(5));
    await tester.tap(find.text('Afficher 2 autres personnes'));
    await tester.pumpAndSettle();
    expect(find.byType(MemberHoursCard), findsNWidgets(7));
  });

  testWidgets('tout est à jour : une icône, pas un emoji', (
    WidgetTester tester,
  ) async {
    await open(tester, _Server(people: 0));
    expect(_tile('Déclarations à contrôler', '0'), findsOneWidget);
    expect(find.text('Tout est à jour'), findsOneWidget);
    expect(find.byIcon(Icons.task_alt_rounded), findsOneWidget);
    expect(_emojis(tester), isEmpty);
  });

  testWidgets('heures en panne : le reste de la page sert encore', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..down = true;
    await open(tester, s);
    expect(_tile('Déclarations à contrôler', '–'), findsOneWidget);
    expect(find.text('7 personnes'), findsOneWidget);
    expect(find.text('Clôture du mois'), findsOneWidget);
    expect(_emojis(tester), isEmpty);
    s.down = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(MemberHoursCard), findsNWidgets(4));
  });

  testWidgets('sans gérer les congés : aucune question au serveur', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await open(
      tester,
      s,
      permissions: const <String>{
        AppPermissions.employeesView,
        AppPermissions.attendanceReview,
      },
    );
    expect(find.byType(AppStatTile), findsOneWidget);
    expect(find.text('Inviter'), findsNothing);
    expect(find.text('Gérer'), findsNothing);
    expect(s.api.calls.where((String c) => c.contains('/leave/')), isEmpty);
  });

  testWidgets('texte agrandi sur petit écran : rien ne déborde', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, _Server());
    tester.view.physicalSize = const Size(960, 7000);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(MemberHoursCard), findsNWidgets(4));
  });
}
