import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_bar_chart.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/features/attendance/presentation/pages/declare_hours_page.dart';
import 'package:jobely/features/home/presentation/providers/calendar_providers.dart';
import 'package:jobely/features/home/presentation/widgets/calendar_legend.dart';
import 'package:jobely/features/home/presentation/widgets/calendar_marks.dart';
import 'package:jobely/features/home/presentation/widgets/work_calendar.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _employee = <String>{
  AppPermissions.attendanceView,
  AppPermissions.attendanceSubmit,
  AppPermissions.leaveView,
  AppPermissions.leaveRequest,
  AppPermissions.payrollView,
};

final DateTime _now = DateTime.now();

/// Mois précédent : ses jours sont tous passés, quel que soit le jour du test.
DateTime _past(int day) => DateTime(_now.year, _now.month - 1, day);

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

JsonMap _entry(String id, DateTime date, String status) => <String, dynamic>{
  'id': id,
  'date': _iso(date),
  'start': '08:00',
  'end': '16:30',
  'endsNextDay': false,
  'breakMinutes': 60,
  'durationMinutes': 450,
  'status': status,
  'cancelled': false,
  'version': 1,
  'own': true,
  'editable': false,
  'canConfirm': false,
  'canContest': false,
  'onBehalf': false,
  'categories': <JsonMap>[
    <String, dynamic>{'id': 'c0', 'name': 'Général'},
  ],
};

JsonMap _leave(String id, String type, DateTime day, String status) =>
    <String, dynamic>{
      'id': id,
      'employee': <String, dynamic>{
        'id': 'm1',
        'firstName': 'Awa',
        'lastName': 'Koffi',
      },
      'typeName': type,
      'start': _iso(day),
      'end': _iso(day),
      'startHalf': false,
      'endHalf': false,
      'days': 1,
      'status': status,
      'declared': false,
      'own': true,
      'canDecide': false,
      'canWithdraw': false,
      'canCancel': false,
    };

class _Server {
  bool hoursFail = false;
  bool holidaysFail = false;

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/time-entries') {
      if (hoursFail) return (500, <String, dynamic>{'code': 'internal'});
      final List<JsonMap> items = <JsonMap>[
        _entry('e1', _past(3), 'submitted'),
        _entry('e2', _past(4), 'confirmed'),
        _entry('e3', _past(5), 'disputed'),
        _entry('e4', _past(6), 'correction_requested'),
      ];
      return (200, <String, dynamic>{'declaredMinutes': 1800, 'items': items});
    }
    if (path == '/time-entries/todo') {
      return (200, <String, dynamic>{'toReview': 0, 'toAnswer': <JsonMap>[]});
    }
    if (path == '/work-categories') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            <String, dynamic>{'id': 'c0', 'name': 'Général', 'isActive': true},
          ],
        },
      );
    }
    if (path == '/leave/requests') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            _leave('l1', 'Permission', _past(10), 'approved'),
            _leave('l2', 'Congé payé', _past(11), 'pending'),
            _leave('l3', 'Paternité', _past(12), 'approved'),
            _leave('l4', 'Congé payé', _past(13), 'rejected'),
          ],
        },
      );
    }
    if (path == '/leave/types') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            for (final String n in <String>[
              'Congé payé',
              'Permission',
              'Maladie',
              'Paternité',
            ])
              <String, dynamic>{
                'id': n,
                'name': n,
                'needsApproval': true,
                'requiresBalance': false,
                'isPaid': true,
              },
          ],
        },
      );
    }
    if (path == '/leave/holidays') {
      if (holidaysFail) return (500, <String, dynamic>{'code': 'internal'});
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            if (r.url.queryParameters['year'] == '${_past(17).year}')
              <String, dynamic>{
                'id': 'h1',
                'date': _iso(_past(17)),
                'name': 'Fête du travail',
                'halfDay': false,
              },
          ],
        },
      );
    }
    return (404, <String, dynamic>{'code': 'not_found'});
  });
}

Future<void> _openPast(WidgetTester tester, _Server s) async {
  await openApp(tester, s.api, AppRoutes.homePath, permissions: _employee);
  await tester.tap(find.byTooltip('Mois précédent'));
  await tester.pumpAndSettle();
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(WorkCalendar)));

Future<void> _select(WidgetTester tester, DateTime day) async {
  _container(tester).read(calendarCursorProvider.notifier).select(day);
  await tester.pumpAndSettle();
}

/// Cellule du calendrier d'après ce qu'entend un lecteur d'écran.
Finder _cell(String label) => find.bySemanticsLabel(RegExp(label));

void main() {
  testWidgets('chaque jour porte le signe de son état', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());

    expect(_cell('Heures remplies, à confirmer'), findsWidgets);
    for (final String state in <String>[
      ', Heures remplies, à confirmer\$',
      ', Heures confirmées\$',
      ', Heures contestées\$',
      ', Correction demandée\$',
      ', Permission\$',
      ', Congé payé \\(En attente\\)\$',
      ', Paternité\$',
      ', Jour férié Fête du travail\$',
    ]) {
      expect(_cell(state), findsOneWidget, reason: state);
    }
    // Demande refusée : rien dans le calendrier.
    expect(_cell(', Congé payé\$'), findsNothing);
  });

  testWidgets('les types d\'absence gardent leur couleur, les autres en gris', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());
    final Finder legend = find.byType(CalendarLegend);
    for (final String label in <String>[
      'Congé payé',
      'Permission',
      'Maladie',
      'Autre absence',
      'Jour férié',
      'Heures contestées',
      'Correction demandée',
      'Jour choisi',
      'Aujourd\'hui',
    ]) {
      expect(
        find.descendant(of: legend, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(
      find.descendant(of: legend, matching: find.text('Paternité')),
      findsNothing,
    );
    // La légende est le pied de page, sous le diagramme.
    expect(
      tester.getTopLeft(legend).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppBarChart)).dy),
    );
  });

  testWidgets('le jour choisi montre ses heures, puis ses absences', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());
    await tester.tap(_cell(', Heures confirmées\$'));
    await tester.pumpAndSettle();
    expect(find.byType(DayCard), findsOneWidget);
    expect(find.text('Temps de travail'), findsOneWidget);
    expect(find.text('08:00 – 16:30\nGénéral'), findsOneWidget);
    expect(find.text('Confirmée'), findsOneWidget);

    await tester.tap(_cell('Jour férié Fête du travail'));
    await tester.pumpAndSettle();
    expect(find.text('Fête du travail'), findsOneWidget);
    expect(find.text('Toute la journée'), findsOneWidget);

    await _select(tester, _past(20));
    expect(find.byType(DayCard), findsNothing);
    expect(find.text("Rien d'enregistré pour ce jour."), findsOneWidget);
  });

  testWidgets('le diagramme additionne les heures du mois affiché', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());
    final AppBarChart chart = tester.widget(find.byType(AppBarChart));
    expect(
      chart.values.fold<double>(0, (double a, double b) => a + b),
      30,
    ); // 4 × 7 h 30
    expect(find.textContaining('30 h au total'), findsOneWidget);
  });

  testWidgets('déclarer depuis un jour : le formulaire s\'ouvre à cette date', (
    WidgetTester tester,
  ) async {
    await openApp(
      tester,
      _Server().api,
      AppRoutes.homePath,
      permissions: _employee,
    );
    final DateTime day = DateTime(_now.year, _now.month, _now.day - 2);
    await _select(tester, day);
    await tester.tap(
      find.text('Déclarer mes heures').evaluate().isNotEmpty
          ? find.text('Déclarer mes heures')
          : find.byTooltip('Déclarer des heures pour ce jour'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DeclareHoursPage), findsOneWidget);
    expect(tester.widget<AppDateField>(find.byType(AppDateField)).value, day);
  });

  testWidgets('un jour à venir ne se déclare pas', (WidgetTester tester) async {
    await openApp(
      tester,
      _Server().api,
      AppRoutes.homePath,
      permissions: _employee,
    );
    await _select(tester, DateTime(_now.year, _now.month, _now.day + 1));
    expect(find.text('Déclarer mes heures'), findsNothing);
    expect(find.byTooltip('Déclarer des heures pour ce jour'), findsNothing);
  });

  testWidgets('une adresse avec une date refusée propose aujourd\'hui', (
    WidgetTester tester,
  ) async {
    await openApp(
      tester,
      _Server().api,
      '${AppRoutes.declareHoursPath}?date=2020-01-01',
      permissions: _employee,
    );
    expect(
      tester.widget<AppDateField>(find.byType(AppDateField)).value,
      DateUtils.dateOnly(_now),
    );
  });

  testWidgets('une panne est dite, jamais montrée comme un mois vide', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..hoursFail = true
      ..holidaysFail = true;
    await openApp(tester, s.api, AppRoutes.homePath, permissions: _employee);
    expect(find.text("Vos heures n'ont pas pu être chargées."), findsOneWidget);
    expect(find.textContaining('le calendrier est incomplet'), findsOneWidget);
    expect(find.byType(AppBarChart), findsNothing);
    expect(find.text("Rien d'enregistré pour ce jour."), findsNothing);

    s
      ..hoursFail = false
      ..holidaysFail = false;
    await tester.tap(find.text('Réessayer').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Réessayer'), findsNothing);
    expect(find.byType(AppBarChart), findsOneWidget);
  });

  testWidgets('sans accès aux congés : ni demande au serveur, ni légende', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await openApp(
      tester,
      s.api,
      AppRoutes.homePath,
      permissions: <String>{
        AppPermissions.attendanceView,
        AppPermissions.attendanceSubmit,
      },
    );
    expect(s.api.calls.where((String c) => c.contains('/leave/')), isEmpty);
    expect(find.text('Autre absence'), findsNothing);
    expect(find.text('Heures confirmées'), findsOneWidget);
  });

  testWidgets('réduire le calendrier à la semaine du jour choisi', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());
    await _select(tester, _past(15));
    await tester.tap(find.byTooltip('Réduire à une semaine'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(WorkCalendar),
        matching: find.text('${_past(15).day}'),
      ),
      findsOneWidget,
    );
    expect(
      _cell('Jour férié Fête du travail\$').evaluate().length,
      lessThan(2),
    );
    await tester.tap(find.byTooltip('Afficher tout le mois'));
    await tester.pumpAndSettle();
    expect(_cell(', Heures confirmées\$'), findsOneWidget);
  });

  testWidgets('texte agrandi sur petit écran : rien ne déborde', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _openPast(tester, _Server());
    tester.view.physicalSize = const Size(960, 9000);
    await tester.pumpAndSettle();
    await _select(tester, _past(4));
    expect(tester.takeException(), isNull);
    expect(find.byType(CalendarLegend), findsOneWidget);
  });

  testWidgets('légende : les catégories défilent, une carte à la fois', (
    WidgetTester tester,
  ) async {
    await _openPast(tester, _Server());
    final Finder title = find.text('Absences');
    // La légende est en pied de page : la faire monter à l'écran.
    await tester.ensureVisible(find.text('Heures confirmées'));
    await tester.pumpAndSettle();
    final double start = tester.getTopLeft(find.text('Heures confirmées')).dx;
    final double before = tester.getTopLeft(title).dx;
    await tester.drag(find.text('Heures confirmées'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    // La deuxième carte a pris exactement la place de la première.
    final double step = before - tester.getTopLeft(title).dx;
    expect(tester.getTopLeft(find.text('Heures confirmées')).dx, start - step);
    expect(step, greaterThan(250));
    await tester.fling(title, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(tester.getTopRight(find.byType(CalendarLegend)).dx, 390 - 24);
    expect(tester.getTopLeft(find.text('Jour choisi')).dx, lessThan(200));
  });

  testWidgets('administrateur : raccourcis en lignes de trois cartes', (
    WidgetTester tester,
  ) async {
    await openApp(
      tester,
      _Server().api,
      AppRoutes.homePath,
      permissions: <String>{
        ..._employee,
        AppPermissions.employeesCreate,
        AppPermissions.rolesManage,
        AppPermissions.subscriptionsManage,
      },
    );
    double top(String label) => tester
        .getTopLeft(
          find.ancestor(of: find.text(label), matching: find.byType(Card)),
        )
        .dy;
    final double first = top('Déclarer mes heures');
    expect(top('Mes heures'), first);
    expect(top('Mes congés'), first);
    final double second = top('Ma paie');
    expect(second, greaterThan(first));
    expect(top('Invitez votre équipe'), second);
    expect(top('Abonnement et facturation'), second);
    await tester.tap(find.text('Mes congés'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkCalendar), findsNothing);
  });
}
