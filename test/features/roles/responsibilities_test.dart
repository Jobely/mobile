import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _owner = <String>{
  AppPermissions.employeesView,
  AppPermissions.organizationManage,
  AppPermissions.rolesAssign,
  AppPermissions.rolesManage,
};

JsonMap _person(String id, String first, String last, {bool account = true}) =>
    <String, dynamic>{
      'id': id,
      'firstName': first,
      'lastName': last,
      'jobTitle': null,
      'hasAccount': account,
    };

final JsonMap _kossi = _person('m1', 'Kossi', 'Mensah');
final JsonMap _marc = _person('m2', 'Marc', 'Dupont');
final JsonMap _paul = _person('m3', 'Paul', 'Adjei', account: false);

/// Serveur fictif : un groupe mené par Marc, une responsabilité créée par
/// l'entreprise et portée par Kossi.
class _Server {
  bool leadersActive = true;
  bool customActive = true;
  List<JsonMap> groups = <JsonMap>[
    <String, dynamic>{
      'id': 'g1',
      'name': 'Atelier',
      'members': <JsonMap>[_kossi, _paul],
      'leaders': <JsonMap>[_marc],
    },
    <String, dynamic>{
      'id': 'g2',
      'name': 'Chantier nord',
      'members': <JsonMap>[_paul],
      'leaders': <JsonMap>[],
    },
  ];
  (int, JsonMap)? refusal;

  static JsonMap _type(
    String id,
    String code,
    String name, {
    String extent = 'company',
    bool builtIn = true,
    bool active = true,
    List<String> rights = const <String>[],
    List<JsonMap> holders = const <JsonMap>[],
  }) => <String, dynamic>{
    'id': id,
    'code': code,
    'name': name,
    'builtIn': builtIn,
    'active': active,
    'rights': rights,
    'extent': extent,
    'holders': holders,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method != 'GET') {
      if (refusal != null) return refusal!;
      if (path == '/roles/r5/active') {
        customActive = (jsonDecode(r.body) as JsonMap)['active'] as bool;
      }
      return (200, <String, dynamic>{});
    }
    return (
      200,
      switch (path) {
        '/groups' => <String, dynamic>{
          'leadersActive': leadersActive,
          'items': groups,
        },
        '/roles' => <String, dynamic>{
          'items': <JsonMap>[
            _type(
              'r1',
              'team_leader',
              "Chef d'équipe",
              extent: 'groups',
              holders: <JsonMap>[
                <String, dynamic>{
                  ..._marc,
                  'groups': <JsonMap>[
                    <String, dynamic>{'id': 'g1', 'name': 'Atelier'},
                  ],
                },
              ],
            ),
            _type('r2', 'hr_manager', 'Responsable RH'),
            _type(
              'r5',
              'c_1',
              'Référent absences',
              extent: 'any',
              builtIn: false,
              active: customActive,
              // « futur » : droit plus récent que l'application.
              rights: <String>['leave', 'futur'],
              holders: <JsonMap>[
                <String, dynamic>{..._kossi, 'groups': <JsonMap>[]},
              ],
            ),
          ],
        },
        '/employees' => <String, dynamic>{
          'items': <JsonMap>[_kossi, _marc, _paul],
          'nextCursor': null,
        },
        _ => <String, dynamic>{
          ..._kossi,
          'workEmail': null,
          'hiredOn': null,
          'department': null,
          'groups': <JsonMap>[],
        },
      },
    );
  });

  Object? sent(String method, String path) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => r.method == method && r.url.path == path)
        .body,
  );

  bool get wrote => api.requests.any(
    (http.Request r) => r.method != 'GET' && !r.url.path.startsWith('/auth'),
  );
}

Future<void> _open(
  WidgetTester tester,
  _Server s,
  String location, {
  Set<String> permissions = _owner,
}) => openApp(tester, s.api, location, permissions: permissions);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _toggle(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byWidgetPredicate(
        (Widget w) => w is AppToggleRow && w.label == label,
      ),
      matching: find.byType(Switch),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('groupes', () {
    testWidgets("la liste montre les personnes et les chefs d'équipe", (
      WidgetTester tester,
    ) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.groupsPath);
      expect(find.text('Atelier'), findsOneWidget);
      expect(find.text('2 personnes'), findsOneWidget);
      expect(find.text('Marc Dupont'), findsOneWidget);
      expect(find.text('1 personne'), findsOneWidget);
      expect(find.text("Aucun chef d'équipe"), findsOneWidget);
      expect(find.textContaining('est désactivée'), findsNothing);

      s.leadersActive = false;
      await _open(tester, s, AppRoutes.groupsPath);
      expect(find.textContaining('est désactivée'), findsOneWidget);
    });

    testWidgets(
      'créer un groupe : une personne au moins, chef avec un compte',
      (WidgetTester tester) async {
        final _Server s = _Server();
        await _open(tester, s, AppRoutes.groupsPath);
        await _tap(tester, 'Créer un groupe');
        await tester.enterText(find.byType(TextFormField), 'Livraison');
        await _tap(tester, 'Enregistrer');
        expect(find.text('Choisissez au moins une personne.'), findsOneWidget);
        expect(s.wrote, isFalse);

        await _tap(tester, 'Choisir les personnes');
        expect(find.text('Paul Adjei'), findsOneWidget);
        await _tap(tester, 'Paul Adjei');
        await _tap(tester, 'Kossi Mensah');
        await _tap(tester, 'Confirmer');
        await _tap(tester, "Choisir les chefs d'équipe");
        // Paul n'a pas de compte : visible une fois, dans le groupe seulement.
        expect(
          find.widgetWithText(CheckboxListTile, 'Paul Adjei'),
          findsNothing,
        );
        await tester.tap(find.widgetWithText(CheckboxListTile, 'Marc Dupont'));
        await tester.tap(find.widgetWithText(CheckboxListTile, 'Kossi Mensah'));
        await tester.pumpAndSettle();
        await _tap(tester, 'Confirmer');
        await _tap(tester, 'Enregistrer');
        final JsonMap body = s.sent('POST', '/groups')! as JsonMap;
        expect(body['name'], 'Livraison');
        expect(body['memberIds'], unorderedEquals(<String>['m1', 'm3']));
        expect(body['leaderIds'], unorderedEquals(<String>['m1', 'm2']));
        expect(find.text('Groupes'), findsOneWidget);
      },
    );

    testWidgets('modifier, nom déjà pris, puis fermer après confirmation', (
      WidgetTester tester,
    ) async {
      final _Server s = _Server()
        ..refusal = (409, <String, dynamic>{'code': 'group_name_taken'});
      await _open(tester, s, AppRoutes.groupLocation('g1'));
      await tester.enterText(find.byType(TextFormField), 'Chantier nord');
      await _tap(tester, 'Enregistrer');
      expect(find.text('Un groupe porte déjà ce nom.'), findsOneWidget);
      expect(s.sent('PUT', '/groups/g1'), <String, dynamic>{
        'name': 'Chantier nord',
        'memberIds': <String>['m1', 'm3'],
        'leaderIds': <String>['m2'],
      });

      s.refusal = null;
      await _tap(tester, 'Fermer ce groupe');
      expect(find.text('Fermer « Atelier » ?'), findsOneWidget);
      expect(s.api.calls, isNot(contains('POST /groups/g1/archive')));
      await _tap(tester, 'Fermer ce groupe');
      expect(s.api.calls, contains('POST /groups/g1/archive'));
    });
  });

  group('types de responsabilité', () {
    testWidgets('créer : un droit au moins, inviter entraîne voir les fiches', (
      WidgetTester tester,
    ) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.rolesPath);
      await _tap(tester, 'Créer une responsabilité');
      expect(find.textContaining('Les salaires et la paie'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Recruteur');
      await _tap(tester, 'Enregistrer');
      expect(find.text('Cochez au moins un droit.'), findsOneWidget);
      expect(s.wrote, isFalse);

      await _toggle(tester, 'Inviter des collaborateurs');
      await _tap(tester, 'Enregistrer');
      expect(s.sent('POST', '/roles'), <String, dynamic>{
        'name': 'Recruteur',
        'rights': <String>['employees', 'invite'],
      });
    });

    testWidgets('désactiver : les personnes concernées sont nommées avant', (
      WidgetTester tester,
    ) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.roleTypeLocation('r5'));
      await _tap(tester, 'Désactiver');
      expect(find.text('Désactiver « Référent absences » ?'), findsOneWidget);
      expect(
        find.textContaining("Kossi Mensah : ces droits s'arrêtent aussitôt"),
        findsOneWidget,
      );
      await _tap(tester, 'Annuler');
      expect(s.wrote, isFalse);

      await _tap(tester, 'Désactiver');
      await _tap(tester, 'Désactiver');
      expect(s.sent('PUT', '/roles/r5/active'), <String, dynamic>{
        'active': false,
      });
      expect(find.textContaining('ses droits sont suspendus'), findsOneWidget);

      // Réactiver ne demande rien : les droits reviennent.
      await _tap(tester, 'Réactiver');
      expect(s.sent('PUT', '/roles/r5/active'), <String, dynamic>{
        'active': true,
      });
    });

    testWidgets('un type de Jobely se désactive mais ne se modifie pas', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Server(), AppRoutes.roleTypeLocation('r1'));
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Enregistrer'), findsNothing);
      expect(find.text('Atelier'), findsOneWidget);
      expect(find.text('Désactiver'), findsOneWidget);
    });
  });

  group("responsabilités d'une personne", () {
    testWidgets("chef d'équipe : sur un ou plusieurs groupes", (
      WidgetTester tester,
    ) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.employeeRolesLocation('m1'));
      await _toggle(tester, "Chef d'équipe");
      // Jamais sur toute l'entreprise.
      expect(
        find.widgetWithText(CheckboxListTile, "Toute l'entreprise"),
        findsNothing,
      );
      await _tap(tester, 'Atelier');
      await _tap(tester, 'Chantier nord');
      await _tap(tester, 'Confirmer');
      expect(find.text('Atelier, Chantier nord'), findsOneWidget);
      await _tap(tester, 'Enregistrer');
      expect(s.sent('PUT', '/roles/employees/m1'), <String, dynamic>{
        'roles': <String>['c_1'],
        'groupRoles': <JsonMap>[
          <String, dynamic>{
            'code': 'team_leader',
            'groupIds': <String>['g1', 'g2'],
          },
        ],
      });
    });

    testWidgets("type de l'entreprise : toute l'entreprise ou un groupe", (
      WidgetTester tester,
    ) async {
      final _Server s = _Server();
      await _open(tester, s, AppRoutes.employeeRolesLocation('m1'));
      await _tap(tester, "S'applique à");
      expect(
        tester
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, "Toute l'entreprise"),
            )
            .value,
        isTrue,
      );
      await _tap(tester, 'Atelier');
      await _tap(tester, 'Confirmer');
      await _tap(tester, 'Enregistrer');
      expect(s.sent('PUT', '/roles/employees/m1'), <String, dynamic>{
        'roles': <String>[],
        'groupRoles': <JsonMap>[
          <String, dynamic>{
            'code': 'c_1',
            'groupIds': <String>['g1'],
          },
        ],
      });
    });

    testWidgets('type désactivé : montré à qui le porte, plus proposé', (
      WidgetTester tester,
    ) async {
      final _Server s = _Server()..customActive = false;
      await _open(tester, s, AppRoutes.employeeRolesLocation('m1'));
      expect(find.text('Référent absences'), findsOneWidget);
      expect(find.textContaining('ses droits sont suspendus'), findsOneWidget);
      await _open(tester, s, AppRoutes.employeeRolesLocation('m2'));
      expect(find.text('Référent absences'), findsNothing);
    });
  });

  testWidgets('sans le droit, aucune page ni appel au serveur', (
    WidgetTester tester,
  ) async {
    for (final (String path, Set<String> permissions)
        in <(String, Set<String>)>[
          (AppRoutes.groupsPath, <String>{AppPermissions.employeesView}),
          (
            AppRoutes.groupLocation('g1'),
            <String>{AppPermissions.employeesView},
          ),
          // Confier n'est pas créer : il faut « roles.manage ».
          (
            AppRoutes.roleTypeLocation('r5'),
            <String>{AppPermissions.rolesAssign},
          ),
          (
            AppRoutes.roleTypeLocation(AppRoutes.newRoleType),
            <String>{AppPermissions.rolesAssign},
          ),
        ]) {
      final _Server s = _Server();
      await _open(tester, s, path, permissions: permissions);
      expect(find.byType(AppFailureView), findsOneWidget, reason: path);
      expect(
        s.api.calls.where(
          (String c) => c.contains('/roles') || c.contains('/groups'),
        ),
        isEmpty,
        reason: path,
      );
    }
    await _open(
      tester,
      _Server(),
      AppRoutes.rolesPath,
      permissions: <String>{AppPermissions.rolesAssign},
    );
    expect(find.text('Responsable RH'), findsOneWidget);
    expect(find.text('Créer une responsabilité'), findsNothing);
    expect(find.text('Groupes'), findsNothing);
  });
}
