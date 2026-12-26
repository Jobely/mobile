import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/presentation/notification_target.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _employee = <String>{
  AppPermissions.attendanceView,
  AppPermissions.attendanceSubmit,
  AppPermissions.leaveView,
  AppPermissions.leaveRequest,
  AppPermissions.payrollView,
};

Map<String, Object?> _item(
  String id,
  String kind, {
  bool read = false,
  int count = 1,
  String? person,
  String? subject,
  Map<String, Object?> data = const <String, Object?>{},
  List<String> roleNames = const <String>[],
}) => <String, Object?>{
  'id': id,
  'kind': kind,
  'at': DateTime.now().toUtc().toIso8601String(),
  'read': read,
  'count': count,
  'person': person == null
      ? null
      : <String, String>{'id': 'm1', 'firstName': person, 'lastName': 'Mensah'},
  'subjectId': subject,
  'data': data,
  'roleNames': roleNames,
};

class _Server {
  _Server(this.items, {this.pageSize = 30});

  final List<Map<String, Object?>> items;
  final int pageSize;
  bool failRead = false;
  List<String> permissions = const <String>[];

  int get unread =>
      items.where((Map<String, Object?> n) => n['read'] == false).length;

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/notifications') {
      final Map<String, String> q = r.url.queryParameters;
      final List<Map<String, Object?>> all = <Map<String, Object?>>[
        for (final Map<String, Object?> n in items)
          if (q['unread'] != 'true' || n['read'] == false) n,
      ];
      final int from = q['cursor'] == null
          ? 0
          : all.indexWhere((Map<String, Object?> n) => n['id'] == q['cursor']) +
                1;
      final List<Map<String, Object?>> page = all
          .skip(from)
          .take(pageSize)
          .toList();
      return (
        200,
        <String, Object?>{
          'unread': unread,
          'items': page,
          'nextCursor': from + pageSize < all.length ? page.last['id'] : null,
        },
      );
    }
    if (path == '/notifications/unread') {
      return (200, <String, Object?>{'unread': unread});
    }
    if (path.startsWith('/notifications/')) {
      if (failRead) return (500, null);
      for (final Map<String, Object?> n in items) {
        if (path.endsWith('read-all') ||
            path == '/notifications/${n['id']}/read') {
          n['read'] = true;
        }
      }
      return (200, <String, Object?>{'unread': unread});
    }
    if (path == '/me') {
      return (
        200,
        <String, Object?>{
          'user': <String, String>{'id': 'u1', 'email': 'awa@demo.test'},
          'company': <String, String>{'id': '', 'displayName': 'Atelier'},
          'employee': <String, String>{'firstName': 'Awa', 'lastName': 'Koffi'},
          'permissions': permissions,
          'subscriptionActive': true,
        },
      );
    }
    return (
      404,
      <String, Object?>{
        'error': <String, Object?>{'code': 'resource_not_found'},
      },
    );
  });
}

Future<void> _open(
  WidgetTester tester,
  _Server s, {
  Set<String> permissions = _employee,
  String? at,
}) {
  s.permissions = permissions.toList(); // relus au démarrage
  return openApp(
    tester,
    s.api,
    at ?? AppRoutes.notificationsPath,
    permissions: permissions,
  );
}

void main() {
  testWidgets('chaque événement a un titre et dit de qui et de quand', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server(<Map<String, Object?>>[
        _item(
          '1',
          'hours.to_review',
          person: 'Kossi',
          count: 3,
          data: <String, Object?>{'date': '2026-12-21'},
        ),
        _item(
          '2',
          'hours.disputed',
          subject: 'e1',
          data: <String, Object?>{'date': '2026-12-21'},
        ),
        _item(
          '3',
          'leave.approved',
          subject: 'l1',
          data: <String, Object?>{'start': '2026-12-28', 'end': '2026-12-30'},
        ),
        _item(
          '4',
          'pay.validated',
          data: <String, Object?>{'month': '2026-11'},
        ),
        _item(
          '5',
          'team.role_granted',
          data: <String, Object?>{
            'roles': <String>['hr_manager', 'finance_manager'],
          },
          roleNames: <String>['Responsable RH', 'Responsable finance'],
        ),
        _item('6', 'futur.evenement'),
      ]),
    );
    expect(find.text('Heures à valider'), findsOneWidget);
    expect(find.text('Kossi Mensah · 3 déclarations'), findsOneWidget);
    expect(find.text('Lundi 21 décembre'), findsOneWidget);
    expect(find.text('28 – 30 déc.'), findsOneWidget);
    expect(find.text('Novembre 2026'), findsOneWidget);
    expect(find.text('Responsable RH · Responsable finance'), findsOneWidget);
    // Une version plus récente du serveur ne casse pas l'écran.
    expect(find.text('Nouveauté dans Jobely'), findsOneWidget);
    expect(find.text('Non lues · 6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Non lue')), findsWidgets);
  });

  test('chaque événement du serveur est connu et mène à la bonne page', () {
    AppNotification n(NotificationKind kind, {int count = 1}) =>
        AppNotification(
          id: 'n',
          kind: kind,
          createdAt: DateTime(2026, 12, 25),
          isUnread: true,
          count: count,
          personId: 'm1',
          subjectId: 's1',
          month: DateTime(2026, 11),
        );
    final Map<NotificationKind, String?> expected = <NotificationKind, String?>{
      NotificationKind.hoursToReview: '/team',
      NotificationKind.hoursDisputed: '/hours/entry/s1',
      NotificationKind.hoursCorrectionRequested: '/hours/entry/s1',
      NotificationKind.hoursEnteredForYou: '/hours/entry/s1',
      NotificationKind.hoursChangedForYou: '/hours/entry/s1',
      NotificationKind.leaveRequested: '/leave/request/s1',
      NotificationKind.leaveDeclared: '/leave/request/s1',
      NotificationKind.leaveWithdrawn: '/leave/request/s1',
      NotificationKind.leaveApproved: '/leave/request/s1',
      NotificationKind.leaveRejected: '/leave/request/s1',
      NotificationKind.leaveCancelled: '/leave/request/s1',
      NotificationKind.leaveEnteredForYou: '/leave/request/s1',
      NotificationKind.payPrepared: '/team/payroll?month=2026-11',
      NotificationKind.payValidated: '/payroll/mine/2026-11',
      NotificationKind.payPayout: '/payroll/mine/2026-11',
      NotificationKind.managerChanged: null,
      NotificationKind.memberAssigned: '/team/member/m1',
      NotificationKind.roleGranted: null,
      NotificationKind.invitationAccepted: '/team/member/m1',
      NotificationKind.dataRequested: '/team/data-requests',
      NotificationKind.dataAnswered: '/profile/corrections',
      NotificationKind.accountDeleted: '/team/member/m1',
      NotificationKind.remindHours: '/hours',
      NotificationKind.remindHoursReview: '/team',
      NotificationKind.remindLeaveReview: '/team/leave',
      NotificationKind.remindMonth: '/team/closing',
      NotificationKind.newLogin: '/profile/devices',
      NotificationKind.mfaRequired: '/profile/two-step',
      NotificationKind.mfaReset: '/profile/two-step',
      NotificationKind.companyDeletionPlanned: '/profile',
      NotificationKind.companyDeletionCancelled: null,
    };
    for (final NotificationKind k in NotificationKind.values) {
      expect(expected.containsKey(k), isTrue, reason: k.code);
      expect(n(k).target?.location, expected[k], reason: k.code);
      expect(NotificationKind.fromCode(k.code), k);
    }
    expect(
      n(NotificationKind.hoursEnteredForYou, count: 2).target?.location,
      '/hours',
    );
  });

  testWidgets('un appui ouvre la page et marque comme lue', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(<Map<String, Object?>>[
      _item('1', 'leave.approved', subject: 'l1'),
      _item('2', 'team.manager_changed', person: 'Kossi'),
    ]);
    await _open(tester, s);
    await tester.tap(find.text("Nouveau chef d'équipe"));
    await tester.pumpAndSettle();
    expect(find.text('Non lues · 1'), findsOneWidget); // rien d'autre à ouvrir
    await tester.tap(find.text('Votre absence est acceptée'));
    await tester.pumpAndSettle();
    expect(
      s.api.calls,
      containsAll(<String>[
        'POST /notifications/1/read',
        'GET /leave/requests/l1',
      ]),
    );
    expect(s.unread, 0);
  });

  testWidgets('si le serveur ne répond pas, elle reste non lue', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(<Map<String, Object?>>[
      _item('1', 'team.manager_changed', person: 'Kossi'),
    ])..failRead = true;
    await _open(tester, s);
    await tester.tap(find.text("Nouveau chef d'équipe"));
    await tester.pumpAndSettle();
    expect(find.text('Non lues · 1'), findsOneWidget);
    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Non lues · 1'), findsOneWidget);
  });

  testWidgets('tout marquer comme lu : jusqu\'à la plus récente affichée', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(<Map<String, Object?>>[
      _item('2', 'leave.approved', subject: 'l1'),
      _item('1', 'leave.rejected', subject: 'l2'),
    ]);
    await _open(tester, s);
    await tester.tap(find.text('Non lues · 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();
    final http.Request r = s.api.requests.firstWhere(
      (http.Request r) => r.url.path.endsWith('read-all'),
    );
    expect(jsonDecode(r.body), <String, String>{'lastId': '2'});
    expect(find.text('Aucune notification'), findsOneWidget);
    expect(find.text('Tout marquer comme lu'), findsNothing);
    await tester.tap(find.text('Toutes'));
    await tester.pumpAndSettle();
    expect(find.text('Votre absence est acceptée'), findsOneWidget);
  });

  testWidgets('la suite se charge à la demande', (WidgetTester tester) async {
    final _Server s = _Server(<Map<String, Object?>>[
      _item('3', 'leave.approved', subject: 'l1'),
      _item('2', 'leave.rejected', subject: 'l2'),
      _item('1', 'leave.cancelled', subject: 'l3'),
    ], pageSize: 2);
    await _open(tester, s);
    expect(find.text('Votre absence est annulée'), findsNothing);
    await tester.tap(find.text('Afficher plus'));
    await tester.pumpAndSettle();
    expect(find.text('Votre absence est annulée'), findsOneWidget);
    expect(find.text('Votre absence est acceptée'), findsOneWidget);
    expect(find.text('Afficher plus'), findsNothing);
  });

  testWidgets(
    'nouvelle responsabilité : les droits sont relus sur le serveur',
    (WidgetTester tester) async {
      final _Server s = _Server(<Map<String, Object?>>[
        _item(
          '1',
          'team.role_granted',
          data: <String, Object?>{
            'roles': <String>['hr_manager'],
          },
          roleNames: <String>['Responsable RH'],
        ),
      ]);
      await _open(tester, s);
      s.permissions = <String>[..._employee, AppPermissions.employeesCreate];
      await tester.tap(find.text('Nouvelle responsabilité'));
      await tester.pumpAndSettle();
      expect(s.api.calls, contains('GET /me'));
      expect(find.text('Bonjour, Awa 👋'), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt_1_outlined), findsOneWidget);
    },
  );

  testWidgets(
    'nouveau responsable : pas d\'accès refusé avec les anciens droits',
    (WidgetTester tester) async {
      final _Server s = _Server(<Map<String, Object?>>[
        _item(
          '1',
          'hours.to_review',
          person: 'Kossi',
          data: <String, Object?>{'date': '2026-12-21'},
        ),
      ]);
      await _open(tester, s);
      s.permissions = <String>[..._employee, AppPermissions.attendanceReview];
      await tester.tap(find.text('Heures à valider'));
      await tester.pumpAndSettle();
      expect(
        s.api.calls,
        containsAll(<String>['GET /me', 'GET /time-entries/review']),
      );
    },
  );

  testWidgets('paies à valider : le bon mois s\'ouvre', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(<Map<String, Object?>>[
      _item('1', 'pay.prepared', data: <String, Object?>{'month': '2026-03'}),
    ]);
    await _open(
      tester,
      s,
      permissions: <String>{..._employee, AppPermissions.payrollEstimateView},
    );
    await tester.tap(find.text('Paie à valider'));
    await tester.pumpAndSettle();
    expect(s.api.calls.where((String c) => c.contains('2026-03')), isNotEmpty);
  });

  testWidgets(
    'accueil : la cloche compte les non lues, puis se met à jour au retour',
    (WidgetTester tester) async {
      final _Server s = _Server(<Map<String, Object?>>[
        _item('1', 'team.manager_changed', person: 'Kossi'),
      ]);
      await _open(tester, s, at: AppRoutes.homePath);
      expect(find.widgetWithText(Badge, '1'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifications, 1 non lue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Nouveau chef d'équipe"));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.text('Bonjour, Awa 👋'), findsOneWidget);

      // Arrivée pendant que l'application était en arrière-plan.
      s.items.add(_item('2', 'team.manager_changed', person: 'Kossi'));
      for (final AppLifecycleState l in <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(l);
      }
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications, 1 non lue'), findsOneWidget);
    },
  );

  testWidgets('rappels : ce qui attend, combien et pour quels jours', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server(<Map<String, Object?>>[
        _item(
          '1',
          'reminder.hours_missing',
          data: <String, Object?>{'date': '2026-12-21'},
        ),
        _item(
          '2',
          'reminder.hours_missing',
          count: 3,
          data: <String, Object?>{'start': '2026-12-14', 'end': '2026-12-19'},
        ),
        _item('3', 'reminder.hours_to_review', count: 4),
        _item('4', 'reminder.leave_to_review'),
        _item(
          '5',
          'reminder.month_to_close',
          data: <String, Object?>{'month': '2026-11'},
        ),
      ]),
    );
    expect(find.text('Pensez à déclarer vos heures'), findsNWidgets(2));
    expect(find.text('Lundi 21 décembre'), findsOneWidget);
    expect(find.text('3 jours · 14 – 19 déc.'), findsOneWidget);
    expect(find.text('4 déclarations'), findsOneWidget);
    expect(find.text('1 demande'), findsOneWidget);
    expect(find.text('Novembre 2026'), findsOneWidget);
  });
}
