import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import '../../helpers/fake_api.dart';

class _Session extends SessionNotifier {
  _Session(this._permissions);

  final Set<String> _permissions;

  @override
  AppSession? build() => AppSession(
    userId: 'u1',
    displayName: 'Awa Koffi',
    firstName: 'Awa',
    permissions: _permissions,
  );
}

/// Serveur fictif : une déclaration de Kossi et trois collaborateurs.
class _Server {
  String status = 'submitted';
  bool own = false;
  bool canConfirm = true;
  bool canContest = true;
  bool editable = false;
  String? comment;
  String? managerId;
  int toReview = 1;
  (int, JsonMap)? refusal;

  JsonMap get _entry => <String, dynamic>{
    'id': 'e1',
    'version': 3,
    'status': status,
    'date': '2026-12-21',
    'start': '08:30',
    'end': '17:00',
    'endsNextDay': false,
    'breakMinutes': 60,
    'durationMinutes': 450,
    'cancelled': false,
    'activity': null,
    'comment': null,
    'onBehalf': false,
    'submittedBy': 'Kossi Mensah',
    'reason': null,
    'own': own,
    'editable': editable,
    'canConfirm': canConfirm,
    'canContest': canContest,
    'employee': _person('m1', 'Kossi', 'Mensah'),
    'lastEvent': <String, dynamic>{
      'type': status,
      'by': 'Marc Dupont',
      'comment': comment,
    },
    'history': <JsonMap>[
      <String, dynamic>{
        'type': status,
        'at': '2026-12-22T08:00:00.000Z',
        'by': 'Marc Dupont',
        'comment': comment,
        'onBehalf': false,
        'hours': <String, dynamic>{
          'date': '2026-12-21',
          'start': '08:30',
          'end': '17:00',
          'endsNextDay': false,
          'durationMinutes': 450,
          'cancelled': false,
        },
      },
    ],
  };

  static JsonMap _person(
    String id,
    String first,
    String last, {
    bool account = true,
  }) => <String, dynamic>{
    'id': id,
    'firstName': first,
    'lastName': last,
    'jobTitle': null,
    'hasAccount': account,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method != 'GET') {
      if (refusal != null) return refusal!;
      final JsonMap body = jsonDecode(r.body) as JsonMap;
      if (path.endsWith('/manager')) managerId = body['managerId'] as String?;
      if (path.endsWith('/confirm')) status = 'confirmed';
      return (200, _entry);
    }
    return (
      200,
      switch (path) {
        '/time-entries/review' => () {
          final bool pending = status == 'submitted';
          final bool shown =
              pending == (r.url.queryParameters['state'] == 'pending') &&
              status != 'confirmed';
          return <String, dynamic>{
            'total': shown ? 1 : 0,
            'items': <JsonMap>[if (shown) _entry],
            'nextCursor': null,
          };
        }(),
        '/time-entries/todo' => <String, dynamic>{
          'toReview': toReview,
          'toAnswer': <JsonMap>[
            <String, dynamic>{
              'id': 'e1',
              'date': '2026-12-21',
              'status': 'disputed',
            },
          ],
        },
        '/time-entries' => <String, dynamic>{
          'declaredMinutes': 450,
          'items': <JsonMap>[_entry],
        },
        '/employees' => <String, dynamic>{
          'items': <JsonMap>[
            _person('m1', 'Kossi', 'Mensah'),
            _person('m2', 'Marc', 'Dupont'),
            _person('m3', 'Paul', 'Adjei', account: false),
          ],
          'nextCursor': null,
        },
        '/employees/m1' => <String, dynamic>{
          ..._person('m1', 'Kossi', 'Mensah'),
          'workEmail': null,
          'hiredOn': null,
          'department': null,
          'manager': managerId == null ? null : _person('m2', 'Marc', 'Dupont'),
        },
        _ => _entry,
      },
    );
  });

  http.Request sent(String method, String path) => api.requests.lastWhere(
    (http.Request r) => r.method == method && r.url.path == path,
  );
}

const Set<String> _manager = <String>{
  AppPermissions.employeesView,
  AppPermissions.attendanceView,
  AppPermissions.attendanceSubmit,
  AppPermissions.attendanceReview,
  AppPermissions.organizationManage,
};

/// Vraie application (routes et dépôts réels) devant le serveur fictif.
Future<void> _open(
  WidgetTester tester,
  _Server server,
  String location, {
  Set<String> permissions = _manager,
}) async {
  tester.view
    ..physicalSize = const Size(1170, 3600)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      ...apiOverrides(client: server.api.client),
      sessionProvider.overrideWith(() => _Session(permissions)),
    ],
  );
  addTearDown(container.dispose);
  final GoRouter router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  router.go(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('confirmer renvoie la version affichée puis vide la liste', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.teamPath);
    expect(find.text('1 déclaration à contrôler'), findsOneWidget);
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(
      jsonDecode(s.sent('POST', '/time-entries/e1/confirm').body),
      <String, dynamic>{'version': 3},
    );
    expect(find.text('Tout est à jour'), findsOneWidget);
  });

  testWidgets(
    'renvoyer exige un motif et distingue correction et contestation',
    (WidgetTester tester) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.teamPath);
      for (final (String choice, String action) in <(String, String)>[
        ('Demander une correction', 'request-correction'),
        ('Contester', 'contest'),
      ]) {
        await tester.tap(find.text('Renvoyer').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(choice));
        await tester.tap(find.text('Renvoyer').last); // sans motif : inactif
        await tester.pumpAndSettle();
        expect(s.api.calls, isNot(contains('POST /time-entries/e1/$action')));
        await tester.enterText(find.byType(TextFormField), 'Pause oubliée');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Renvoyer').last);
        await tester.pumpAndSettle();
        expect(
          jsonDecode(s.sent('POST', '/time-entries/e1/$action').body),
          <String, dynamic>{'version': 3, 'reason': 'Pause oubliée'},
        );
      }
    },
  );

  testWidgets('heures saisies par soi-même : pas de bouton Confirmer', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server()..canConfirm = false, AppRoutes.teamPath);
    expect(find.text('Confirmer'), findsNothing);
    expect(
      find.textContaining('une autre personne doit les confirmer'),
      findsOneWidget,
    );
  });

  testWidgets('propriétaire : il confirme ses heures, sans se les renvoyer', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server()
        ..own = true
        ..editable = true,
      AppRoutes.teamPath,
    );
    expect(find.text('Confirmer'), findsOneWidget);
    expect(find.text('Renvoyer'), findsNothing);
  });

  testWidgets('sans droit de contrôle : collaborateurs seulement', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(
      tester,
      s,
      AppRoutes.teamPath,
      permissions: const <String>{AppPermissions.employeesView},
    );
    expect(find.text('Collaborateurs'), findsOneWidget);
    expect(s.api.calls, isNot(contains('GET /time-entries/review')));
  });

  testWidgets('contestée : le collaborateur lit le motif et maintient', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..own = true
      ..editable = true
      ..canConfirm = false
      ..canContest = false
      ..status = 'disputed'
      ..comment = 'Départ vu à 16 h';
    await _open(tester, s, AppRoutes.hoursEntryLocation('e1'));
    expect(find.text('Marc Dupont : « Départ vu à 16 h »'), findsOneWidget);
    expect(find.text('Corriger'), findsOneWidget);
    await tester.tap(find.text('Maintenir mes heures'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Inventaire');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenir mes heures').last);
    await tester.pumpAndSettle();
    expect(
      jsonDecode(s.sent('POST', '/time-entries/e1/maintain').body),
      <String, dynamic>{'version': 3, 'reason': 'Inventaire'},
    );
  });

  testWidgets('correction demandée : motif obligatoire, pas de « maintenir »', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..own = true
      ..editable = true
      ..canConfirm = false
      ..canContest = false
      ..status = 'correction_requested'
      ..comment = 'Pause oubliée';
    await _open(tester, s, AppRoutes.hoursEntryLocation('e1'));
    expect(find.text('Maintenir mes heures'), findsNothing);
    await tester.tap(find.text('Corriger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer la correction'));
    await tester.pumpAndSettle();
    expect(s.api.calls, isNot(contains('PUT /time-entries/e1')));
    await tester.enterText(find.byType(TextFormField).last, 'Corrigé');
    await tester.tap(find.text('Enregistrer la correction'));
    await tester.pumpAndSettle();
    expect(
      jsonDecode(s.sent('PUT', '/time-entries/e1').body),
      containsPair('reason', 'Corrigé'),
    );
  });

  testWidgets('choisir le responsable : personnes avec un compte seulement', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.employeeLocation('m1'));
    expect(find.text('Aucun responsable'), findsOneWidget);
    await tester.tap(find.text('Choisir son responsable'));
    await tester.pumpAndSettle();
    expect(find.text('Paul Adjei'), findsNothing);
    await tester.tap(find.text('Marc Dupont'));
    await tester.pumpAndSettle();
    expect(
      jsonDecode(s.sent('PUT', '/employees/m1/manager').body),
      <String, dynamic>{'managerId': 'm2'},
    );
    expect(find.text('Marc Dupont'), findsOneWidget); // de retour sur la fiche

    s.refusal = (409, <String, dynamic>{'code': 'manager_cycle'});
    await tester.tap(find.text('Choisir son responsable'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aucun responsable'));
    await tester.pumpAndSettle();
    expect(find.textContaining('dépend déjà'), findsOneWidget);
  });

  testWidgets('déclarer pour un collaborateur exige un motif', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.memberHoursLocation('m1'));
    expect(
      s.sent('GET', '/time-entries').url.queryParameters['employeeId'],
      'm1',
    );
    await tester.tap(find.text('Déclarer des heures'));
    await tester.pumpAndSettle();
    expect(find.text('Pour Kossi Mensah'), findsOneWidget);
    expect(find.textContaining('Motif (visible'), findsOneWidget);
  });

  testWidgets("l'accueil montre ce qui attend l'utilisateur", (
    WidgetTester tester,
  ) async {
    await _open(tester, _Server(), AppRoutes.homePath);
    expect(find.text('Heures à revoir'), findsOneWidget);
    await tester.tap(find.text('1 déclaration à contrôler'));
    await tester.pumpAndSettle();
    expect(find.text('Mon équipe'), findsOneWidget);
  });
}
