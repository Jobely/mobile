import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/app/app.dart';
import 'package:jobely/features/notifications/domain/push_messaging.dart';
import 'package:jobely/features/notifications/presentation/providers/push_providers.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import '../../helpers/fake_api.dart';

const String _list = 'GET /notifications';

class _Phone implements PushMessaging {
  _Phone({this.configured = true, this.current = PushPermission.notAsked});

  final bool configured;
  PushPermission current;
  PushPermission answer = PushPermission.granted;
  final List<String> calls = <String>[];
  final StreamController<String> _ids = StreamController<String>.broadcast();
  final StreamController<void> incoming = StreamController<void>.broadcast();
  final StreamController<String?> taps = StreamController<String?>();

  @override
  Future<bool> start() async => configured;

  @override
  Future<void> register() async {
    calls.add('register');
    _ids.add('fid_1234567890');
  }

  @override
  Stream<String> get registrations => _ids.stream;

  @override
  Future<void> unregister() async => calls.add('unregister');

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> askPermission() async {
    calls.add('ask');
    return current = answer;
  }

  @override
  Stream<void> get received => incoming.stream;

  @override
  Stream<String?> get opened => taps.stream;
}

class _Server {
  bool enabled = true;
  bool offline = false;
  bool active = true;
  int unread = 0;

  late FakeApi api = FakeApi(_answer);

  Future<(int, Object?)> _answer(http.Request r) async {
    if (offline) throw http.ClientException('hors ligne');
    final String path = r.url.path;
    return switch (path) {
      '/auth/refresh' => (200, FakeApi.session(1)),
      '/auth/logout' => (204, null),
      '/me' => (
        200,
        <String, Object?>{
          'user': <String, String>{'id': 'u1', 'email': 'awa@demo.test'},
          'company': <String, String>{'id': 'c1', 'displayName': 'Atelier'},
          'employee': <String, String>{'firstName': 'Awa', 'lastName': 'Koffi'},
          'permissions': <String>['leave.view'],
          'subscriptionActive': active,
        },
      ),
      '/notifications/device' => (200, <String, bool>{'enabled': enabled}),
      '/notifications/unread' => (200, <String, int>{'unread': unread}),
      '/notifications' => (
        200,
        <String, Object?>{
          'unread': 1,
          'items': <Object>[
            <String, Object?>{
              'id': 'n1',
              'kind': 'leave.approved',
              'at': '2026-12-25T10:00:00Z',
              'read': false,
              'count': 1,
              'person': null,
              'subjectId': 'l1',
              'data': <String, String>{},
            },
          ],
          'nextCursor': null,
        },
      ),
      _ => (404, <String, String>{'code': 'not_found'}),
    };
  }

  Iterable<Object?> get registered => <Object?>[
    for (final http.Request r in api.requests)
      if (r.url.path == '/notifications/device') jsonDecode(r.body),
  ];
}

Future<ProviderContainer> _launch(
  WidgetTester tester,
  _Server s,
  _Phone phone,
) async {
  tester.view
    ..physicalSize = const Size(1170, 3600)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localeTestValue = const Locale('fr');
  tester.platformDispatcher.localesTestValue = const <Locale>[Locale('fr')];
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      ...apiOverrides(client: s.api.client),
      pushMessagingProvider.overrideWithValue(phone),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const JobelyApp()),
  );
  await _settle(tester);
  return container;
}

/// L'écran de bienvenue est animé en continu : pas de `pumpAndSettle`.
Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _comeBack(WidgetTester tester) async {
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
  await _settle(tester);
}

void main() {
  testWidgets('connecté : le téléphone est inscrit, puis la question posée', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final _Phone phone = _Phone();
    final ProviderContainer c = await _launch(tester, s, phone);
    expect(phone.calls, <String>['register', 'ask']);
    expect(s.registered, <Object>[
      <String, String>{
        'installationId': 'fid_1234567890',
        'platform': 'android',
        'locale': 'fr',
      },
    ]);
    expect(c.read(pushControllerProvider), PushStatus.active);
  });

  testWidgets(
    'sans Firebase, ou si le serveur n\'envoie rien : aucune question',
    (WidgetTester tester) async {
      final _Phone none = _Phone(configured: false);
      await _launch(tester, _Server(), none);
      expect(none.calls, isEmpty);

      final _Phone phone = _Phone();
      final ProviderContainer c = await _launch(
        tester,
        _Server()..enabled = false,
        phone,
      );
      expect(phone.calls, <String>['register']);
      expect(c.read(pushControllerProvider), PushStatus.unavailable);
    },
  );

  testWidgets('déconnecté ou abonnement en défaut : jamais inscrit', (
    WidgetTester tester,
  ) async {
    final _Server out = _Server()
      ..api = FakeApi((_) async => (404, null), refreshToken: null);
    final _Phone phone = _Phone();
    await _launch(tester, out, phone);
    expect(phone.calls, <String>['unregister']);

    final _Phone other = _Phone();
    await _launch(tester, _Server()..active = false, other);
    expect(other.calls, isEmpty);
  });

  testWidgets(
    'hors ligne au lancement : une session gardée n\'est pas prise pour une déconnexion',
    (WidgetTester tester) async {
      final _Phone phone = _Phone();
      await _launch(tester, _Server()..offline = true, phone);
      expect(phone.calls, isEmpty);
    },
  );

  testWidgets('la déconnexion désinscrit le téléphone', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final _Phone phone = _Phone();
    final ProviderContainer c = await _launch(tester, s, phone);
    phone.calls.clear();
    await s.api.client.closeSession();
    c.read(sessionProvider.notifier).signOut();
    await _settle(tester);
    expect(phone.calls, <String>['unregister']);
  });

  testWidgets('refus : pas de nouvelle question, un bouton dans la liste', (
    WidgetTester tester,
  ) async {
    final _Phone phone = _Phone(current: PushPermission.denied)
      ..answer = PushPermission.denied;
    await _launch(tester, _Server(), phone);
    expect(phone.calls, <String>['register']);
    phone.taps.add(null);
    await _settle(tester);
    expect(find.textContaining('ne s\'affichent pas'), findsOneWidget);
    await tester.tap(find.text('Les activer'));
    await _settle(tester);
    expect(
      find.textContaining('dans les réglages du téléphone'),
      findsOneWidget,
    );

    // Autorisées dans les réglages du téléphone.
    phone.current = PushPermission.granted;
    await _comeBack(tester);
    expect(find.textContaining('ne s\'affichent pas'), findsNothing);
  });

  testWidgets('un appui ouvre la page de la notification', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final _Phone phone = _Phone()
      ..taps.add('n1'); // l'appui a lancé l'application
    await _launch(tester, s, phone);
    await _settle(tester);
    expect(
      s.api.calls,
      containsAll(<String>[
        'POST /notifications/n1/read',
        'GET /leave/requests/l1',
      ]),
    );
  });

  testWidgets('arrivée pendant l\'utilisation : la cloche se met à jour', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final _Phone phone = _Phone();
    await _launch(tester, s, phone);
    expect(find.byTooltip('Notifications'), findsOneWidget);
    s.unread = 2;
    phone.incoming.add(null);
    await _settle(tester);
    expect(find.byTooltip('Notifications, 2 non lues'), findsOneWidget);
  });

  testWidgets('liste gardée en arrière-plan : relue au retour', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    final _Phone phone = _Phone();
    await _launch(tester, s, phone);
    phone.taps.add(null);
    await _settle(tester);
    int loads() => s.api.calls.where((String c) => c == _list).length;
    final int before = loads();
    expect(before, greaterThan(0));
    await _comeBack(tester);
    expect(loads(), before + 1);
  });
}
