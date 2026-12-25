import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

class _Server {
  Map<String, Object?> preferences = <String, Object?>{
    'hours': true,
    'leave': true,
    'pay': true,
    'team': true,
    'reminder': true,
  };
  Map<String, Object?> reminders = <String, Object?>{
    'hours': 'off',
    'reviewAfterDays': null,
    'closeDay': null,
    'sendHour': 9,
    'excluded': <Object>[],
  };
  bool fail = false;

  late final FakeApi api = FakeApi((http.Request r) async {
    if (r.method == 'PUT') {
      if (fail) return (500, null);
      final Map<String, Object?> body =
          jsonDecode(r.body) as Map<String, Object?>;
      if (r.url.path == '/notifications/preferences') {
        return (200, preferences = body);
      }
      return (
        200,
        reminders = <String, Object?>{...body, 'excluded': <Object>[]},
      );
    }
    return switch (r.url.path) {
      '/auth/refresh' => (200, FakeApi.session(1)),
      '/notifications/preferences' => (200, preferences),
      '/notifications/reminders' => (200, reminders),
      '/notifications' => (
        200,
        <String, Object?>{'unread': 0, 'items': <Object>[], 'nextCursor': null},
      ),
      '/employees' => (
        200,
        <String, Object?>{
          'total': 2,
          'items': <Object>[
            _person('m1', 'Kossi', 'Mensah', account: true),
            _person('m2', 'Paul', 'Adjei', account: false),
          ],
          'nextCursor': null,
        },
      ),
      _ => (404, <String, String>{'code': 'resource_not_found'}),
    };
  });

  static Map<String, Object?> _person(
    String id,
    String first,
    String last, {
    required bool account,
  }) => <String, Object?>{
    'id': id,
    'firstName': first,
    'lastName': last,
    'jobTitle': null,
    'status': 'active',
    'hasAccount': account,
  };

  Object? get saved => jsonDecode(
    api.requests.lastWhere((http.Request r) => r.method == 'PUT').body,
  );
}

Future<void> _pick(WidgetTester tester, String current, String wanted) async {
  await tester.tap(find.text(current).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(wanted).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chacun coupe une catégorie ; le reste ne change pas', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await openApp(
      tester,
      s.api,
      AppRoutes.notificationsPath,
      permissions: <String>{AppPermissions.attendanceView},
    );
    await tester.tap(find.byTooltip('Réglages des notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(5));
    // Les rappels de l'entreprise ne le regardent pas.
    expect(find.text('Rappels de l\'entreprise'), findsNothing);

    await tester.tap(find.text('Congés'));
    await tester.pumpAndSettle();
    expect(s.saved, <String, Object?>{
      'hours': true,
      'leave': false,
      'pay': true,
      'team': true,
      'reminder': true,
    });
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, isFalse);
  });

  testWidgets('un échec remet l\'interrupteur en place et le dit', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..fail = true;
    await openApp(
      tester,
      s.api,
      AppRoutes.notificationSettingsPath,
      permissions: <String>{},
    );
    await tester.tap(find.text('Paie'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).at(2)).value, isTrue);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('l\'entreprise règle ses rappels', (WidgetTester tester) async {
    final _Server s = _Server();
    await openApp(
      tester,
      s.api,
      AppRoutes.notificationSettingsPath,
      permissions: <String>{
        AppPermissions.attendanceClosePeriod,
        AppPermissions.employeesView,
      },
    );
    await tester.tap(find.text('Rappels de l\'entreprise'));
    await tester.pumpAndSettle();
    expect(find.text('Jamais'), findsNWidgets(3));
    expect(find.text('Heure d\'envoi'), findsNothing); // rien à envoyer

    await _pick(tester, 'Jamais', 'Chaque semaine');
    await _pick(tester, 'Jamais', 'Après 3 jours');
    await _pick(tester, 'Jamais', 'À partir du 5');
    await _pick(tester, '09:00', '17:00');

    await tester.tap(find.text('Personnes sans rappel d\'heures'));
    await tester.pumpAndSettle();
    expect(find.text('Paul Adjei'), findsNothing); // sans compte
    await tester.tap(find.text('Kossi Mensah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(s.saved, <String, Object?>{
      'hours': 'weekly',
      'reviewAfterDays': 3,
      'closeDay': 5,
      'sendHour': 17,
      'excluded': <String>['m1'],
    });
    expect(find.text('Réglages des notifications'), findsOneWidget);
  });

  testWidgets('valeurs hors des propositions gardées ; tout se désactive', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..reminders = <String, Object?>{
        'hours': 'daily',
        'reviewAfterDays': 4,
        'closeDay': 1,
        'sendHour': 8,
        'excluded': <Object>[
          <String, String>{'id': 'm9', 'firstName': 'Sara', 'lastName': 'Doe'},
        ],
      };
    await openApp(
      tester,
      s.api,
      AppRoutes.remindersPath,
      permissions: <String>{AppPermissions.companySettingsManage},
    );
    expect(find.text('Après 4 jours'), findsOneWidget);
    expect(find.text('À partir du 1er'), findsOneWidget);
    expect(find.text('Sara Doe'), findsOneWidget);
    await _pick(tester, 'Chaque jour', 'Jamais');
    await _pick(tester, 'Après 4 jours', 'Jamais');
    await _pick(tester, 'À partir du 1er', 'Jamais');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(s.saved, <String, Object?>{
      'hours': 'off',
      'reviewAfterDays': null,
      'closeDay': null,
      'sendHour': 8,
      'excluded': <String>['m9'],
    });
  });

  testWidgets('sans le droit, la page des rappels ne s\'ouvre pas', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await openApp(
      tester,
      s.api,
      AppRoutes.remindersPath,
      permissions: <String>{AppPermissions.attendanceReview},
    );
    expect(s.api.calls, isNot(contains('GET /notifications/reminders')));
  });
}
