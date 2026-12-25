import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/attendance/data/api_attendance_repository.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/pages/declare_hours_page.dart';
import 'package:jobely/features/attendance/presentation/pages/hours_entry_page.dart';
import 'package:jobely/features/attendance/presentation/pages/hours_history_page.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';

import '../../helpers/fake_api.dart';

/// Serveur fictif d'une seule déclaration de nuit, modifiable.
class _Server {
  int version = 1;
  bool cancelled = false;
  String start = '22:00';
  (int, JsonMap)? refusal;

  JsonMap get _hours => <String, dynamic>{
    'date': '2026-12-21',
    'start': start,
    'end': '06:00',
    'endsNextDay': true,
    'breakMinutes': 30,
    'durationMinutes': cancelled ? 0 : 450,
    'cancelled': cancelled,
    'activity': 'Chantier A',
    'comment': null,
  };

  JsonMap get entry => <String, dynamic>{
    ..._hours,
    'id': 'e1',
    'version': version,
    'status': 'submitted',
    'editable': true,
    'own': true,
    'canConfirm': false,
    'canContest': false,
    'employee': <String, dynamic>{
      'id': 'm1',
      'firstName': 'Afi',
      'lastName': 'Lawson',
    },
    'onBehalf': true,
    'submittedBy': 'Awa Koffi',
    'reason': 'Sans téléphone',
    'history': <JsonMap>[
      <String, dynamic>{
        'type': 'submitted',
        'at': '2026-12-22T08:00:00.000Z',
        'by': 'Awa Koffi',
        'comment': 'Sans téléphone',
        'onBehalf': true,
        'hours': _hours,
      },
    ],
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    if (r.url.path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method == 'GET' && r.url.path == '/time-entries') {
      return (
        200,
        <String, dynamic>{
          'declaredMinutes': cancelled ? 0 : 450,
          'items': <JsonMap>[entry],
        },
      );
    }
    if (r.method != 'GET') {
      if (refusal != null) return refusal!;
      version++;
      cancelled = r.url.path.endsWith('/cancel');
    }
    return (200, entry);
  });

  JsonMap get lastBody => jsonDecode(api.requests.last.body) as JsonMap;
}

Future<void> _open(WidgetTester tester, _Server server, String location) async {
  tester.view.physicalSize = const Size(1200, 3000);
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <GoRoute>[
      GoRoute(
        path: AppRoutes.hoursPath,
        builder: (_, _) => const Scaffold(body: HoursHistoryPage()),
      ),
      GoRoute(
        path: AppRoutes.declareHoursPath,
        builder: (_, _) => const DeclareHoursPage(),
      ),
      GoRoute(
        path: AppRoutes.hoursEntryPath,
        builder: (_, GoRouterState s) =>
            HoursEntryPage(entryId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.correctHoursPath,
        builder: (_, GoRouterState s) =>
            CorrectHoursPage(entryId: s.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        attendanceRepositoryProvider.overrideWith(
          (Ref ref) => ApiAttendanceRepository(server.api.client),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('dépôt', () {
    test('envoie des heures locales, jamais de durée', () async {
      final _Server s = _Server();
      final TimesheetEntry e = await ApiAttendanceRepository(s.api.client)
          .submit(
            TimesheetDraft(
              date: DateTime(2026, 12, 21),
              start: const LocalTime(22, 0),
              end: const LocalTime(6, 5),
              breakMinutes: 30,
              project: 'Chantier A',
            ),
          );
      expect(s.lastBody, <String, dynamic>{
        'date': '2026-12-21',
        'start': '22:00',
        'end': '06:05',
        'breakMinutes': 30,
        'activity': 'Chantier A',
      });
      expect(e.durationMinutes, 450); // valeur du serveur
      expect(e.endsNextDay, isTrue);
    });

    test('demande la semaine entière, même à cheval sur deux mois', () async {
      final _Server s = _Server();
      final WeekHours w = await ApiAttendanceRepository(s.api.client)
          .loadWeek(DateTime(2026, 12, 28));
      expect(s.api.requests.last.url.queryParameters, <String, String>{
        'from': '2026-12-28',
        'to': '2027-01-03',
      });
      expect(w.declaredMinutes, 450);
    });

    test('traduit les refus du serveur', () async {
      Future<void> refused(JsonMap body, AppFailureType type) async {
        final _Server s = _Server()..refusal = (409, body);
        await expectLater(
          ApiAttendanceRepository(s.api.client).cancel(
            await ApiAttendanceRepository(s.api.client)
                .loadEntry('e1')
                .then((TimesheetDetails d) => d.entry),
            reason: 'Erreur',
          ),
          throwsA(
            isA<AppFailure>().having((AppFailure f) => f.type, 't', type),
          ),
        );
      }

      const Map<String, AppFailureType> codes = <String, AppFailureType>{
        'time_entry_overlap': AppFailureType.hoursOverlap,
        'time_entry_changed': AppFailureType.hoursChanged,
        'time_entry_not_editable': AppFailureType.hoursNotEditable,
        'period_closed': AppFailureType.hoursPeriodClosed,
      };
      for (final MapEntry<String, AppFailureType> c in codes.entries) {
        await refused(<String, dynamic>{'code': c.key}, c.value);
      }
      const Map<String, AppFailureType> rules = <String, AppFailureType>{
        'notInFuture': AppFailureType.hoursInFuture,
        'tooOld': AppFailureType.hoursTooOld,
        'isString': AppFailureType.invalidData,
      };
      for (final MapEntry<String, AppFailureType> r in rules.entries) {
        await refused(<String, dynamic>{
          'code': 'validation_error',
          'fields': <JsonMap>[
            <String, dynamic>{
              'field': 'end',
              'rules': <String>[r.key],
            },
          ],
        }, r.value);
      }
    });
  });

  testWidgets(
    'la semaine mène au détail, avec la nuit et la saisie par un tiers',
    (WidgetTester tester) async {
      await _open(tester, _Server(), AppRoutes.hoursPath);
      expect(find.text('Total déclaré : 7 h 30'), findsOneWidget);
      await tester.tap(find.textContaining('22:00 – 06:00 (lendemain)'));
      await tester.pumpAndSettle();
      expect(find.text('Détail des heures'), findsOneWidget);
      expect(
        find.text('Saisie par Awa Koffi. Motif : Sans téléphone'),
        findsOneWidget,
      );
      expect(find.textContaining('« Sans téléphone »'), findsOneWidget);
    },
  );

  testWidgets('corriger : formulaire prérempli, version affichée renvoyée', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.hoursEntryLocation('e1'));
    await tester.tap(find.text('Corriger'));
    await tester.pumpAndSettle();
    expect(
      find.text('La fin est le lendemain (travail de nuit).'),
      findsOneWidget,
    );
    await tester.tap(find.text('Enregistrer la correction'));
    await tester.pumpAndSettle();
    final http.Request put = s.api.requests.firstWhere(
      (http.Request r) => r.method == 'PUT',
    );
    expect(put.url.path, '/time-entries/e1');
    expect(jsonDecode(put.body), <String, dynamic>{
      'date': '2026-12-21',
      'start': '22:00',
      'end': '06:00',
      'breakMinutes': 30,
      'activity': 'Chantier A',
      'version': 1,
    });
    // Retour à la semaine de la déclaration, pas à la semaine en cours.
    expect(find.text('Mes heures'), findsOneWidget);
    expect(s.api.requests.last.url.queryParameters['from'], '2026-12-21');
  });

  testWidgets(
    'un chevauchement garde la saisie ; une version périmée recharge',
    (WidgetTester tester) async {
      final _Server s = _Server()
        ..refusal = (409, <String, dynamic>{'code': 'time_entry_overlap'});
      await _open(tester, s, AppRoutes.correctHoursLocation('e1'));
      await tester.enterText(find.byType(TextFormField).at(1), 'Chantier B');
      await tester.tap(find.text('Enregistrer la correction'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('déjà déclarées sur cette plage'),
        findsOneWidget,
      );
      expect(find.text('Chantier B'), findsOneWidget);

      s
        ..refusal = (409, <String, dynamic>{'code': 'time_entry_changed'})
        ..version = 2
        ..start = '21:00';
      await tester.tap(find.text('Enregistrer la correction'));
      await tester.pumpAndSettle();
      expect(find.textContaining("vient d'être modifiée"), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);
    },
  );

  testWidgets('annuler exige un motif puis affiche 0 h', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.hoursEntryLocation('e1'));
    await tester.tap(find.text('Annuler ces heures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ramener à 0 h'));
    await tester.pumpAndSettle();
    expect(s.api.calls, isNot(contains('POST /time-entries/e1/cancel')));

    await tester.enterText(find.byType(TextFormField).last, 'Mauvais jour');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ramener à 0 h'));
    await tester.pumpAndSettle();
    expect(s.api.calls, contains('POST /time-entries/e1/cancel'));
    expect(find.text('Annulée'), findsOneWidget);
    expect(find.text('Annuler ces heures'), findsNothing);
  });
}
