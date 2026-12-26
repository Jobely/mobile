import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/attendance/presentation/pages/hours_history_page.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

/// Chef d'équipe : `ai.use` ne va jamais seul.
const Set<String> _lead = <String>{'ai.use', 'attendance.review'};
const JsonMap _nothing = <String, dynamic>{
  'hoursToReview': 0,
  'hoursToAnswer': 0,
  'leaveToReview': 0,
  'monthToClose': null,
};

JsonMap _message(String id, String role, String text) => <String, dynamic>{
  'id': id,
  'role': role,
  'text': text,
  'at': '2026-12-26T09:00:00.000Z',
};

class _Server {
  _Server({
    this.available = true,
    this.enabled = true,
    this.canEnable = false,
    this.used = 0,
    this.limit = 10,
    this.todo = _nothing,
  });

  bool available;
  bool enabled;
  final bool canEnable;
  int used;
  final int? limit;
  final JsonMap todo;
  List<JsonMap> messages = <JsonMap>[];

  /// Erreur renvoyée à la prochaine question.
  (int, String)? refusal;

  /// La réponse est enregistrée puis perdue en route.
  bool lost = false;
  Completer<void>? gate;

  JsonMap get _overview => <String, dynamic>{
    'available': available,
    'enabled': enabled,
    'canEnable': canEnable,
    'used': used,
    'limit': limit,
    'todo': todo,
    'messages': messages,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    switch ('${r.method} ${r.url.path}') {
      case 'POST /auth/refresh':
        return (200, FakeApi.session(1));
      case 'GET /assistant':
        return (200, _overview);
      case 'PUT /assistant/settings':
        enabled = (jsonDecode(r.body) as JsonMap)['enabled'] as bool;
        return (200, _overview);
      case 'DELETE /assistant/messages':
        messages = <JsonMap>[];
        return (204, null);
      case 'POST /assistant/messages':
        await gate?.future;
        if (refusal case (final int status, final String code)) {
          return (status, <String, dynamic>{'code': code});
        }
        used++;
        final List<JsonMap> added = <JsonMap>[
          _message(
            'q$used',
            'user',
            (jsonDecode(r.body) as JsonMap)['text'] as String,
          ),
          _message('a$used', 'assistant', 'Réponse $used'),
        ];
        messages = <JsonMap>[...messages, ...added];
        if (lost) throw http.ClientException('coupure');
        return (
          200,
          <String, dynamic>{'messages': added, 'used': used, 'limit': limit},
        );
      default:
        return (404, <String, dynamic>{'code': 'not_found'});
    }
  });

  int get asked =>
      api.calls.where((String c) => c == 'POST /assistant/messages').length;
}

Future<void> _open(
  WidgetTester tester,
  _Server server, {
  Set<String> permissions = _lead,
  String location = AppRoutes.assistantPath,
}) => openApp(tester, server.api, location, permissions: permissions);

Future<void> _ask(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.byTooltip('Envoyer'));
}

String _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

NavigationBar _bar(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar));

List<String> _tabs(WidgetTester tester) => <String>[
  for (final Widget d in _bar(tester).destinations)
    (d as NavigationDestination).label,
];

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));

void main() {
  group('onglet', () {
    testWidgets('au milieu de la barre, plus de bouton sur l\'accueil', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Server(), location: AppRoutes.homePath);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(_tabs(tester)[2], 'Jobe');
      await tester.tap(_tab('Jobe'));
      await tester.pumpAndSettle();
      expect(find.text('Votre question'), findsOneWidget);
      // La barre reste là, sur le bon onglet.
      expect(_bar(tester).selectedIndex, 2);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('absent, et page refusée, sans le droit', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server();
      await _open(
        tester,
        server,
        permissions: const <String>{'attendance.review'},
      );
      expect(_tabs(tester), hasLength(4));
      expect(find.text('Jobe'), findsNothing);
      expect(find.text('Votre question'), findsNothing);
      expect(server.api.calls, isNot(contains('GET /assistant')));
    });

    testWidgets('absent quand l\'accès est bloqué', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Server(), location: AppRoutes.homePath);
      _container(tester).read(sessionProvider.notifier).restrictBilling();
      await tester.pumpAndSettle();
      expect(find.text('Jobe'), findsNothing);
    });

    testWidgets('changer d\'onglet pendant l\'attente garde la réponse', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server()..gate = Completer<void>();
      await _open(tester, server);
      await _ask(tester, 'Qui est absent ?');
      await tester.pump();
      await tester.tap(_tab('Accueil'));
      await tester.pumpAndSettle();
      await tester.tap(_tab('Jobe'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Jobe prépare sa réponse…'), findsOneWidget);
      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(server.asked, 1);
      expect(find.text('Réponse 1'), findsOneWidget);
    });

    testWidgets('changer de compte pendant l\'attente ne montre rien', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server()..gate = Completer<void>();
      await _open(tester, server);
      await _ask(tester, 'Question privée');
      await tester.pump();
      await tester.tap(_tab('Accueil'));
      await tester.pumpAndSettle();
      _container(tester)
          .read(sessionProvider.notifier)
          .signedIn(
            const AppSession(
              userId: 'u2',
              displayName: 'Sara Mensah',
              firstName: 'Sara',
              permissions: _lead,
            ),
          );
      await tester.pumpAndSettle();
      await tester.tap(_tab('Jobe'));
      await tester.pumpAndSettle();
      expect(find.text('Question privée'), findsNothing);
      server.messages = <JsonMap>[];
      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Question privée'), findsNothing);
      expect(find.text('Réponse 1'), findsNothing);
    });
  });

  group('conversation', () {
    testWidgets('question, attente, réponse et messages restants', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server()..gate = Completer<void>();
      await _open(tester, server);
      expect(find.text('10 messages restants aujourd\'hui'), findsOneWidget);
      expect(find.textContaining('détail privé'), findsOneWidget);

      await _ask(tester, '  Qui est absent ?  ');
      await tester.pump();
      expect(find.text('Jobe prépare sa réponse…'), findsOneWidget);
      // Pas de double envoi pendant l'attente.
      await _ask(tester, 'Encore');
      await tester.pump();

      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(server.asked, 1);
      expect(jsonDecode(server.api.requests.last.body), <String, dynamic>{
        'text': 'Qui est absent ?',
      });
      expect(find.text('Qui est absent ?'), findsOneWidget);
      expect(find.text('Réponse 1'), findsOneWidget);
      expect(find.text('9 messages restants aujourd\'hui'), findsOneWidget);
    });

    testWidgets('une question proposée s\'envoie d\'un geste', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server();
      await _open(tester, server);
      await tester.tap(find.text('Que dois-je faire en priorité ?'));
      await tester.pumpAndSettle();
      expect(find.text('Réponse 1'), findsOneWidget);
      expect(find.byType(ActionChip), findsNothing);
    });

    testWidgets('une question vide ne part pas', (WidgetTester tester) async {
      final _Server server = _Server();
      await _open(tester, server);
      await _ask(tester, '   ');
      await tester.pumpAndSettle();
      expect(server.asked, 0);
    });

    testWidgets('dernier message utilisé : plus de saisie', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Server(used: 9));
      expect(find.text('1 message restant aujourd\'hui'), findsOneWidget);
      await _ask(tester, 'Dernière');
      await tester.pumpAndSettle();
      expect(find.text('Réponse 1'), findsNothing);
      expect(find.text('Réponse 10'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('Jobe revient demain'), findsOneWidget);
    });

    testWidgets('sans limite : aucun compteur', (WidgetTester tester) async {
      await _open(tester, _Server(limit: null));
      expect(find.byType(TextField), findsOneWidget);
      expect(find.textContaining('aujourd\'hui'), findsNothing);
    });

    testWidgets('effacer demande confirmation et ne rend pas de messages', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server();
      await _open(tester, server);
      await _ask(tester, 'Bonjour');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('Désactiver Jobe'), findsNothing);
      await tester.tap(find.text('Effacer la conversation'));
      await tester.pumpAndSettle();
      expect(server.api.calls, isNot(contains('DELETE /assistant/messages')));
      await tester.tap(find.text('Effacer la conversation'));
      await tester.pumpAndSettle();
      expect(server.api.calls, contains('DELETE /assistant/messages'));
      expect(find.text('Réponse 1'), findsNothing);
      expect(find.text('9 messages restants aujourd\'hui'), findsOneWidget);
    });
  });

  group('échecs', () {
    for (final (int status, String code, String message)
        in <(int, String, String)>[
          (503, 'assistant_exhausted', 'Jobe a atteint sa limite du jour'),
          (502, 'assistant_unavailable', 'Jobe ne répond pas'),
          (429, 'assistant_limit_reached', 'tous vos messages du jour'),
        ]) {
      testWidgets('$code : message clair, question gardée', (
        WidgetTester tester,
      ) async {
        final _Server server = _Server()..refusal = (status, code);
        await _open(tester, server);
        await _ask(tester, 'Ma question');
        await tester.pumpAndSettle();
        expect(find.textContaining(message), findsOneWidget);
        expect(_field(tester), 'Ma question');
        expect(find.text('10 messages restants aujourd\'hui'), findsOneWidget);
      });
    }

    testWidgets('réponse perdue en route : retrouvée, sans erreur', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server()..lost = true;
      await _open(tester, server);
      await _ask(tester, 'Ma question');
      await tester.pumpAndSettle();
      expect(server.asked, 1);
      expect(find.text('Réponse 1'), findsOneWidget);
      expect(_field(tester), isEmpty);
      expect(find.text('9 messages restants aujourd\'hui'), findsOneWidget);
    });

    testWidgets('désactivé entre-temps : la saisie disparaît', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server();
      await _open(tester, server);
      server
        ..enabled = false
        ..refusal = (409, 'assistant_disabled');
      await _ask(tester, 'Ma question');
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('n\'est pas activé'), findsWidgets);
    });
  });

  group('activation', () {
    testWidgets('le propriétaire lit ce qui est envoyé, active, désactive', (
      WidgetTester tester,
    ) async {
      final _Server server = _Server(enabled: false, canEnable: true);
      await _open(tester, server);
      expect(find.textContaining('Cloudflare'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Activer Jobe'));
      await tester.pumpAndSettle();
      expect(server.enabled, isTrue);
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Désactiver Jobe'));
      await tester.pumpAndSettle();
      expect(server.enabled, isTrue);
      await tester.tap(find.text('Désactiver Jobe'));
      await tester.pumpAndSettle();
      expect(server.enabled, isFalse);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('les autres ne peuvent pas l\'activer', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Server(enabled: false));
      expect(find.text('Activer Jobe'), findsNothing);
      expect(find.textContaining('Seul le propriétaire'), findsOneWidget);
    });

    testWidgets('service non configuré : rien à activer', (
      WidgetTester tester,
    ) async {
      await _open(
        tester,
        _Server(available: false, enabled: false, canEnable: true),
      );
      expect(find.text('Jobe n\'est pas encore disponible.'), findsOneWidget);
      expect(find.text('Activer Jobe'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });
  });

  testWidgets('à faire : affiché même désactivé, et ouvre la bonne page', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Server(
        enabled: false,
        todo: const <String, dynamic>{
          'hoursToReview': 0,
          'hoursToAnswer': 2,
          'leaveToReview': 0,
          'monthToClose': '2026-11',
        },
      ),
      permissions: const <String>{..._lead, 'attendance.submit'},
    );
    expect(find.text('2 de vos déclarations à revoir'), findsOneWidget);
    expect(find.textContaining('2026 : mois à clôturer'), findsOneWidget);
    await tester.tap(find.text('2 de vos déclarations à revoir'));
    await tester.pumpAndSettle();
    expect(find.byType(HoursHistoryPage), findsOneWidget);
  });
}
