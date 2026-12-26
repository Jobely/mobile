import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/document_sharer.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _hr = <String>{'data_requests.manage', 'employees.view'};

JsonMap _request(
  String id, {
  String? field,
  String? value,
  String? message,
  String status = 'received',
  String dueAt = '2099-01-25T09:00:00.000Z',
  String? answer,
}) => <String, dynamic>{
  'id': id,
  'field': field,
  'value': value,
  'message': message,
  'status': status,
  'receivedAt': '2026-12-26T09:00:00.000Z',
  'dueAt': dueAt,
  'closedAt': status == 'received' ? null : '2026-12-27T09:00:00.000Z',
  'answer': answer,
  'handledBy': status == 'received' ? null : 'Sara Mensah',
};

JsonMap _team(
  JsonMap request, {
  String name = 'Kossi',
  String? current,
  bool own = false,
  bool archived = false,
  bool canDecide = true,
}) => <String, dynamic>{
  ...request,
  'employee': <String, dynamic>{
    'id': 'm2',
    'firstName': name,
    'lastName': 'Mensah',
    'archived': archived,
  },
  'current': current,
  'own': own,
  'canDecide': canDecide,
};

class _Server {
  _Server({this.team = const <JsonMap>[]});

  List<JsonMap> own = <JsonMap>[];
  List<JsonMap> team;
  (int, Object?)? refusal;
  final List<SharedDocument> shared = <SharedDocument>[];

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/auth/confirm-password') return (204, null);
    if (r.method == 'POST' && refusal != null) return refusal!;
    if (path == '/me/export') {
      return (
        200,
        (
          name: 'mes-donnees-2026-12-26.pdf',
          mimeType: 'application/pdf',
          bytes: Uint8List.fromList(<int>[1, 2, 3]),
        ),
      );
    }
    if (path.startsWith('/me/data-requests')) {
      if (path.endsWith('/withdraw')) {
        own = <JsonMap>[
          _request('d1', field: 'jobTitle', value: 'X', status: 'withdrawn'),
        ];
      } else if (r.method == 'POST') {
        final JsonMap b = jsonDecode(r.body) as JsonMap;
        own = <JsonMap>[
          _request(
            'd9',
            field: b['field'] as String?,
            value: b['value'] as String?,
            message: b['message'] as String?,
          ),
          ...own,
        ];
      }
      return (
        200,
        <String, dynamic>{
          'file': <String, dynamic>{
            'firstName': 'Awa',
            'lastName': 'Koffi',
            'jobTitle': 'Couturière',
            'workEmail': null,
            'workPhone': null,
            'employeeNumber': 'A-1',
            'hiredOn': '2024-03-04',
          },
          'items': own,
        },
      );
    }
    if (path == '/data-requests') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            for (final JsonMap t in team)
              if ((t['status'] == 'received') ==
                  (r.url.queryParameters['state'] == 'open'))
                t,
          ],
        },
      );
    }
    if (path == '/data-requests/todo') {
      return (200, <String, dynamic>{'open': team.length});
    }
    if (path.startsWith('/data-requests/')) {
      team = <JsonMap>[];
      return (200, <String, dynamic>{});
    }
    return (404, <String, dynamic>{'code': 'resource_not_found'});
  });

  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;
}

Future<void> _open(
  WidgetTester tester,
  _Server s,
  String location, [
  Set<String> permissions = const <String>{},
]) => openApp(
  tester,
  s.api,
  location,
  permissions: permissions,
  overrides: <Override>[
    shareDocumentProvider.overrideWithValue(
      (SharedDocument d, Rect? origin) async => s.shared.add(d),
    ),
  ],
);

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

void main() {
  testWidgets('export : mot de passe à chaque fois, puis partage du PDF', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    // L'accès bloqué garde l'export : même action que dans le profil.
    await _open(tester, s, AppRoutes.restrictedPath);
    for (int i = 1; i <= 2; i++) {
      await _tap(tester, 'Exporter mes données');
      expect(s.shared.length, i - 1);
      await tester.enterText(find.byType(TextFormField), 'secret');
      await _tap(tester, 'Confirmer');
      expect(s.shared.length, i);
    }
    expect(s.shared.last.name, 'mes-donnees-2026-12-26.pdf');
    expect(
      s.api.calls.where((String c) => c == 'POST /auth/confirm-password'),
      hasLength(2),
    );
    expect(
      s.api.requests
          .lastWhere((http.Request r) => r.url.path == '/me/export')
          .url
          .queryParameters,
      <String, String>{'lang': 'fr'},
    );
  });

  testWidgets('export : mot de passe annulé, rien ne part', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.restrictedPath);
    await _tap(tester, 'Exporter mes données');
    await _tap(tester, 'Annuler');
    expect(s.api.calls, isNot(contains('GET /me/export')));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('demander la correction d\'une information, puis la retirer', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.ownDataRequestsPath);
    expect(find.text('Aucune demande pour le moment.'), findsOneWidget);
    expect(find.text('Non renseigné'), findsNWidgets(2));

    await _tap(tester, 'Fonction');
    await _tap(tester, 'Envoyer la demande');
    expect(
      find.text("Indiquez une valeur différente de l'actuelle."),
      findsOneWidget,
    );
    await tester.enterText(_field('Bonne valeur'), ' Styliste ');
    await _tap(tester, 'Envoyer la demande');
    expect(s.sent('POST /me/data-requests'), <String, dynamic>{
      'field': 'jobTitle',
      'value': 'Styliste',
    });
    expect(find.text('Demande envoyée.'), findsOneWidget);
    // Une seule demande à la fois : la ligne ne s'ouvre plus.
    expect(find.text('En attente'), findsNWidgets(2));
    await _tap(tester, 'Couturière');
    expect(find.text('Envoyer la demande'), findsNothing);

    await _tap(tester, 'Retirer ma demande');
    expect(s.api.calls, contains('POST /me/data-requests/d9/withdraw'));
    expect(find.text('Retirée'), findsOneWidget);
    expect(find.text('Retirer ma demande'), findsNothing);
  });

  testWidgets('vider une information facultative, jamais le nom', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newDataRequestLocation('employeeNumber'));
    await tester.enterText(_field('Bonne valeur'), '');
    await _tap(tester, 'Envoyer la demande');
    expect(s.sent('POST /me/data-requests'), <String, dynamic>{
      'field': 'employeeNumber',
      'value': null,
    });
    expect(find.text('À effacer'), findsOneWidget);

    await _tap(tester, 'Nom');
    await tester.enterText(_field('Bonne valeur'), '');
    await tester.pumpAndSettle();
    expect(find.text('Ce champ est obligatoire.'), findsOneWidget);
  });

  testWidgets('date d\'embauche : choisie ou effacée, jamais identique', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newDataRequestLocation('hiredOn'));
    await _tap(tester, 'Envoyer la demande');
    expect(s.api.calls, isNot(contains('POST /me/data-requests')));
    await _tap(tester, 'Effacer la date');
    await _tap(tester, 'Envoyer la demande');
    expect(s.sent('POST /me/data-requests'), <String, dynamic>{
      'field': 'hiredOn',
      'value': null,
    });
  });

  testWidgets('demande libre : le texte est obligatoire, un refus s\'affiche', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newDataRequestLocation('other'));
    await _tap(tester, 'Envoyer la demande');
    expect(find.text('Ce champ est obligatoire.'), findsOneWidget);
    await tester.enterText(_field('Que faut-il corriger ?'), 'Lundi : 8 h');
    s.refusal = (409, <String, dynamic>{'code': 'data_request_pending'});
    await _tap(tester, 'Envoyer la demande');
    expect(
      find.text('Une demande est déjà en attente pour cette information.'),
      findsOneWidget,
    );
    s.refusal = null;
    await _tap(tester, 'Envoyer la demande');
    expect(s.sent('POST /me/data-requests'), <String, dynamic>{
      'message': 'Lundi : 8 h',
    });
  });

  testWidgets('traiter : la valeur actuelle et la demandée, puis confirmer', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(
      team: <JsonMap>[
        _team(
          _request(
            'd1',
            field: 'hiredOn',
            value: '2024-03-14',
            dueAt: '2020-01-01T09:00:00.000Z',
          ),
          current: '2024-03-04',
        ),
      ],
    );
    await _open(tester, s, AppRoutes.dataRequestsPath, _hr);
    expect(find.text('Kossi Mensah'), findsOneWidget);
    expect(find.text('4 mars 2024'), findsOneWidget);
    expect(find.text('14 mars 2024'), findsOneWidget);
    expect(find.textContaining('En retard'), findsOneWidget);

    await _tap(tester, 'Accepter');
    expect(find.text('Corriger la fiche ?'), findsOneWidget);
    await _tap(tester, 'Annuler');
    expect(s.api.calls, isNot(contains('POST /data-requests/d1/accept')));
    await _tap(tester, 'Accepter');
    await _tap(tester, 'Accepter');
    expect(s.sent('POST /data-requests/d1/accept'), isEmpty);
    expect(find.text('Aucune demande à traiter.'), findsOneWidget);
  });

  testWidgets('refuser demande un motif ; une demande libre, une réponse', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(
      team: <JsonMap>[_team(_request('d1', message: 'Lundi : 8 h'))],
    );
    await _open(tester, s, AppRoutes.dataRequestsPath, _hr);
    await _tap(tester, 'Traitée');
    await tester.enterText(find.byType(TextFormField), 'Heures corrigées');
    await tester.pump();
    await _tap(tester, 'Confirmer');
    expect(s.sent('POST /data-requests/d1/accept'), <String, dynamic>{
      'answer': 'Heures corrigées',
    });

    s.team = <JsonMap>[_team(_request('d2', field: 'jobTitle', value: 'Chef'))];
    await _tap(tester, 'Terminées');
    await _tap(tester, 'À traiter');
    await _tap(tester, 'Refuser');
    await tester.enterText(find.byType(TextFormField), 'Pas de changement');
    await tester.pump();
    await _tap(tester, 'Refuser');
    expect(s.sent('POST /data-requests/d2/refuse'), <String, dynamic>{
      'answer': 'Pas de changement',
    });
  });

  testWidgets('sa propre demande et une personne partie', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(
      team: <JsonMap>[
        _team(
          _request('d1', field: 'jobTitle', value: 'Chef'),
          name: 'Awa',
          own: true,
          canDecide: false,
        ),
      ],
    );
    await _open(tester, s, AppRoutes.dataRequestsPath, _hr);
    expect(find.text('Accepter'), findsNothing);
    expect(find.text('Refuser'), findsNothing);
    expect(find.textContaining("quelqu'un d'autre"), findsOneWidget);

    s.team = <JsonMap>[
      _team(_request('d2', field: 'jobTitle', value: 'Chef'), archived: true),
    ];
    await _tap(tester, 'Terminées');
    await _tap(tester, 'À traiter');
    expect(find.text('Accepter'), findsNothing);
    expect(find.text('Refuser'), findsOneWidget);
  });

  testWidgets('page réservée au droit, comptée à l\'accueil', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server(
      team: <JsonMap>[_team(_request('d1', message: 'x'))],
    );
    await _open(tester, s, AppRoutes.dataRequestsPath);
    expect(s.api.calls, isNot(contains('GET /data-requests')));

    await _open(tester, s, AppRoutes.homePath, _hr);
    await _tap(tester, '1 rectification à traiter');
    expect(find.text('Demandes de rectification'), findsOneWidget);
  });
}
