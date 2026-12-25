import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _view = <String>{AppPermissions.payrollEstimateView};
const Set<String> _finance = <String>{..._view, AppPermissions.payrollValidate};

String _month(int offset) {
  final DateTime now = DateTime.now();
  return DateTime(
    now.year,
    now.month + offset,
  ).toIso8601String().substring(0, 7);
}

const String _path = '/payroll/contributions';

class _Server {
  bool asksPassword = false;
  (int, JsonMap)? refusal;
  List<JsonMap> items = <JsonMap>[];

  static JsonMap version([
    JsonMap more = const <String, dynamic>{},
  ]) => <String, dynamic>{
    'from': _month(-6),
    'name': 'Caisse de retraite',
    'mode': 'percent',
    'employee': '4',
    'employer': '17.5',
    'ceiling': '600000',
    'types': <String>['monthly_salary', 'hourly'],
    'includeBonuses': true,
    'excluded': <JsonMap>[
      <String, dynamic>{'id': 'm9', 'firstName': 'Ali', 'lastName': 'Parti'},
    ],
    'recordedAt': '2026-06-01T09:00:00.000Z',
    'by': 'Awa Koffi',
    ...more,
  };

  static JsonMap item(
    String id,
    List<JsonMap> history, {
    JsonMap? current,
    String? endedFrom,
    bool neverApplied = false,
  }) => <String, dynamic>{
    'id': id,
    'endedFrom': endedFrom,
    'neverApplied': neverApplied,
    'current': current,
    'history': history,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/auth/confirm-password') {
      asksPassword = false;
      return (204, null);
    }
    if (r.method == 'POST') {
      if (asksPassword) {
        return (
          403,
          <String, dynamic>{'code': 'password_confirmation_required'},
        );
      }
      if (refusal != null) return refusal!;
    }
    if (path == '/payroll/compensations') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[
            <String, dynamic>{
              'id': 'm1',
              'firstName': 'Kossi',
              'lastName': 'Mensah',
              'jobTitle': null,
              'types': <String>['monthly_salary'],
            },
          ],
        },
      );
    }
    return (200, <String, dynamic>{'currency': 'XOF', 'items': items});
  });

  JsonMap sent(String path) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => r.method == 'POST' && r.url.path == path)
        .body,
  ) as JsonMap;

  int count(String call) => api.calls.where((String c) => c == call).length;
}

Future<void> _open(
  WidgetTester tester,
  _Server server,
  String location, [
  Set<String> permissions = _finance,
]) => openApp(tester, server.api, location, permissions: permissions);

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

String _text(WidgetTester tester, String label) =>
    tester.widget<TextFormField>(_field(label)).controller!.text;

Finder _shows(String text) => find.byWidgetPredicate(
  (Widget w) =>
      w is Text && (w.data ?? '').replaceAll(RegExp(r'\s'), ' ').contains(text),
);

bool _toggle(WidgetTester tester, String label) => tester
    .widget<AppToggleRow>(
      find.byWidgetPredicate(
        (Widget w) => w is AppToggleRow && w.label == label,
      ),
    )
    .value;

const String _employee = 'Part retenue au collaborateur (%)';
const String _employer = "Part payée par l'entreprise (%)";
const String _name = 'Nom de la cotisation';

void main() {
  test('pourcentages : 0 exclu, 100 au plus, trois décimales', () {
    expect(parsePercent('4,5'), '4.5');
    expect(parsePercent(' 100 '), '100');
    expect(parsePercent('0.125'), '0.125');
    for (final String bad in <String>[
      '',
      '0',
      '-1',
      '100,1',
      '1.2345',
      '1e2',
      '4%',
      "4'; drop table x",
    ]) {
      expect(parsePercent(bad), isNull, reason: bad);
    }
  });

  test('nom : ni balise, ni guillemet, ni formule', () {
    for (final String ok in <String>[
      "Caisse d'assurance (part A)",
      'Épargne 2 %',
      '',
    ]) {
      expect(Validators.plainName(ok), isNull, reason: ok);
    }
    for (final String bad in <String>['=1+1', '<b>x</b>', 'a"b', 'a;b', '-x']) {
      expect(Validators.plainName(bad), ValidationError.invalidName);
    }
  });

  testWidgets('liste : règles, prochain changement, historique, arrêtées', (
    WidgetTester tester,
  ) async {
    final JsonMap now = _Server.version();
    final JsonMap later = _Server.version(<String, dynamic>{
      'from': _month(2),
      'employee': '5',
    });
    final JsonMap old = _Server.version(<String, dynamic>{
      'name': 'Mutuelle',
      'mode': 'fixed',
      'employee': '2500',
      'employer': null,
      'ceiling': null,
      'excluded': <JsonMap>[],
    });
    final _Server s = _Server()
      ..items = <JsonMap>[
        _Server.item('k1', <JsonMap>[later, now], current: now),
        _Server.item('k2', <JsonMap>[old], endedFrom: _month(-1)),
        _Server.item(
          'k3',
          <JsonMap>[
            _Server.version(<String, dynamic>{'name': 'Erreur'}),
          ],
          endedFrom: _month(-6),
          neverApplied: true,
        ),
      ];
    await _open(tester, s, AppRoutes.contributionsPath);
    expect(_shows('Jobely ne fournit aucun taux'), findsOneWidget);
    expect(_shows('Collaborateur : 4 %'), findsWidgets);
    expect(_shows('Entreprise : 17,5 %'), findsWidgets);
    expect(_shows('Plafond : 600 000 F CFA par mois'), findsWidgets);
    expect(_shows("Sur : Salaire mensuel, À l'heure, primes"), findsWidgets);
    expect(_shows('Sauf : Ali Parti'), findsWidgets);
    expect(_shows('Collaborateur : 5 %'), findsOneWidget); // à venir
    expect(find.text('Arrêtées'), findsOneWidget);
    expect(_shows('Collaborateur : 2 500 F CFA'), findsOneWidget);
    expect(_shows("Ne s'applique plus à partir de"), findsOneWidget);
    expect(find.text('Saisie par erreur, jamais appliquée'), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget); // pas les arrêtées
    await _tap(tester, 'Historique (2)');
    expect(_shows('Awa Koffi'), findsNWidgets(2));
  });

  testWidgets('créer : rien de prérempli, contrôles, mot de passe', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..asksPassword = true;
    await _open(tester, s, AppRoutes.contributionsPath);
    expect(find.text('Aucune cotisation'), findsOneWidget);
    await _tap(tester, 'Ajouter une cotisation');
    expect(_text(tester, _employee), isEmpty);
    expect(_text(tester, _employer), isEmpty);

    await _tap(tester, 'Enregistrer');
    expect(_shows('Choisissez au moins un type'), findsOneWidget);
    expect(s.count('POST $_path'), 0);

    await tester.enterText(_field(_name), '<script>');
    await tester.enterText(_field(_employee), '120');
    await _tap(tester, 'Salaire mensuel');
    await _tap(tester, 'Enregistrer');
    expect(_shows('Lettres, chiffres et ponctuation simple'), findsOneWidget);
    expect(_shows('Entre 0 et 100'), findsOneWidget);
    expect(s.count('POST $_path'), 0);

    await tester.enterText(_field(_name), 'Caisse de retraite');
    await tester.enterText(_field(_employee), '4,5');
    await tester.enterText(
      _field('Plafond mensuel, facultatif (F CFA)'),
      '600 000',
    );
    await tester.pump();
    expect(_shows('600 000 F CFA par mois'), findsOneWidget);
    await _tap(tester, 'Personnes non concernées');
    await _tap(tester, 'Kossi Mensah');
    await _tap(tester, 'Confirmer');
    expect(find.text('Kossi Mensah'), findsOneWidget);
    await _tap(tester, 'Enregistrer');
    expect(find.text('Confirmez votre mot de passe'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'le-bon',
    );
    await _tap(tester, 'Confirmer');
    expect(s.sent(_path), <String, dynamic>{
      'name': 'Caisse de retraite',
      'mode': 'percent',
      'employee': '4.5',
      'ceiling': '600000',
      'types': <String>['monthly_salary'],
      'includeBonuses': false,
      'excluded': <String>['m1'],
      'from': _month(-1), // le mois de paie affiché par défaut
    });
    expect(_shows('Jobely ne fournit aucun taux'), findsOneWidget); // liste
    expect(find.text(_name), findsNothing);
  });

  testWidgets('montant fixe : pas de plafond, valeurs effacées', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newContributionPath);
    await tester.enterText(_field(_name), 'Mutuelle');
    await tester.enterText(_field(_employee), '4');
    await _tap(tester, 'Montant fixe');
    expect(find.text('Plafond mensuel, facultatif (F CFA)'), findsNothing);
    expect(_text(tester, 'Part retenue au collaborateur (F CFA)'), isEmpty);
    await tester.enterText(
      _field("Part payée par l'entreprise (F CFA)"),
      '3 000',
    );
    await _tap(tester, "À l'heure");
    await _tap(tester, 'Enregistrer');
    final JsonMap sent = s.sent(_path);
    expect(sent['mode'], 'fixed');
    expect(sent['employer'], '3000');
    expect(sent.containsKey('employee'), isFalse);
    expect(sent.containsKey('ceiling'), isFalse);
  });

  testWidgets('modifier : règles reprises, exclusion conservée, mois choisi', (
    WidgetTester tester,
  ) async {
    final JsonMap now = _Server.version();
    final _Server s = _Server()
      ..items = <JsonMap>[
        _Server.item('k1', <JsonMap>[now], current: now),
      ];
    await _open(tester, s, AppRoutes.contributionsPath);
    await _tap(tester, 'Modifier');
    expect(_text(tester, _employer), '17,5');
    expect(_text(tester, 'Plafond mensuel, facultatif (F CFA)'), '600000');
    expect(_toggle(tester, 'Salaire mensuel'), isTrue);
    expect(_toggle(tester, 'À la journée'), isFalse);
    expect(_toggle(tester, 'Compter aussi les primes'), isTrue);
    await tester.enterText(_field(_employee), '5');
    for (int i = 0; i < 3; i++) {
      await tester.ensureVisible(find.byTooltip('Mois suivant'));
      await tester.tap(find.byTooltip('Mois suivant'));
      await tester.pumpAndSettle();
    }
    await _tap(tester, 'Enregistrer');
    expect(s.sent('$_path/k1/changes'), <String, dynamic>{
      'name': 'Caisse de retraite',
      'mode': 'percent',
      'employee': '5',
      'employer': '17.5',
      'ceiling': '600000',
      'types': <String>['monthly_salary', 'hourly'],
      'includeBonuses': true,
      'excluded': <String>['m9'],
      'from': _month(2),
    });
  });

  testWidgets("refus du serveur : motif clair, la saisie n'est pas perdue", (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.newContributionPath);
    await tester.enterText(_field(_name), 'Retraite');
    await tester.enterText(_field(_employee), '4');
    await _tap(tester, 'Salaire mensuel');
    for (final (String code, int status, String message)
        in <(String, int, String)>[
          ('contribution_name_taken', 409, 'porte déjà ce nom'),
          ('contribution_ended', 409, 'Cette cotisation est arrêtée'),
          ('own_compensation_forbidden', 403, 'Seul le propriétaire peut vous'),
        ]) {
      s.refusal = (status, <String, dynamic>{'code': code});
      await _tap(tester, 'Enregistrer');
      expect(_shows(message), findsOneWidget, reason: code);
      expect(_text(tester, _name), 'Retraite');
    }
  });

  testWidgets('arrêter à partir du mois en cours, ou saisie par erreur', (
    WidgetTester tester,
  ) async {
    final JsonMap now = _Server.version();
    final _Server s = _Server()
      ..items = <JsonMap>[
        _Server.item('k1', <JsonMap>[now], current: now),
      ];
    await _open(tester, s, AppRoutes.contributionsPath);
    await _tap(tester, 'Arrêter');
    await _tap(tester, 'Retour');
    expect(s.count('POST $_path/k1/end'), 0);
    await _tap(tester, 'Arrêter');
    await _tap(tester, 'Arrêter');
    expect(s.sent('$_path/k1/end'), <String, dynamic>{'from': _month(0)});
    await _tap(tester, 'Arrêter');
    await _tap(tester, 'Saisie par erreur');
    await _tap(tester, 'Annuler cette saisie');
    expect(s.sent('$_path/k1/end'), <String, dynamic>{'from': _month(-6)});
  });

  testWidgets('consultation seule ; sans droit, aucun appel', (
    WidgetTester tester,
  ) async {
    final JsonMap now = _Server.version();
    final _Server s = _Server()
      ..items = <JsonMap>[
        _Server.item('k1', <JsonMap>[now], current: now),
      ];
    await _open(tester, s, AppRoutes.contributionsPath, _view);
    expect(_shows('Caisse de retraite'), findsOneWidget);
    expect(find.text('Modifier'), findsNothing);
    expect(find.text('Arrêter'), findsNothing);
    expect(find.text('Ajouter une cotisation'), findsNothing);

    for (final (String path, Set<String> rights) in <(String, Set<String>)>[
      (AppRoutes.contributionsPath, const <String>{AppPermissions.payrollView}),
      (AppRoutes.newContributionPath, _view),
      (AppRoutes.changeContributionLocation('k1'), _view),
    ]) {
      final _Server closed = _Server();
      await _open(tester, closed, path, rights);
      expect(
        closed.api.calls.where((String c) => c.contains('payroll')),
        isEmpty,
        reason: path,
      );
    }
  });
}
