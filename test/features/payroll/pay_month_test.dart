import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _view = <String>{
  AppPermissions.employeesView,
  AppPermissions.payrollEstimateView,
};
const Set<String> _manager = <String>{
  ..._view,
  AppPermissions.compensationConfigure,
  AppPermissions.payrollValidate,
};
const Set<String> _owner = <String>{..._manager, AppPermissions.rolesAssign};
const Set<String> _self = <String>{AppPermissions.payrollView};

final DateTime _month = DateTime(DateTime.now().year, DateTime.now().month - 1);
final String _m = _month.toIso8601String().substring(0, 7);
final String _base = '/payroll/months/$_m';
final String _sheet = '$_base/employees/m1';
final String _page = AppRoutes.paySheetLocation(_month, 'm1');

/// Serveur fictif : la paie de Kossi, et celle de Sara déjà validée.
class _Server {
  bool asksPassword = false;
  bool fourEyes = false;
  bool canEdit = true;
  bool canValidate = true;
  String status = 'open';
  bool outdated = false;
  String total = '150000';
  String? gap;
  String? employerTotal;
  List<JsonMap> contributions = <JsonMap>[];
  List<String> warnings = <String>[];
  List<JsonMap> alerts = <JsonMap>[];
  JsonMap? estimate;
  (int, JsonMap)? refusal;
  List<JsonMap> lines = <JsonMap>[
    line('comp-1', 'compensation', '150000', <String, dynamic>{
      'type': 'monthly_salary',
      'proposed': '150000',
      'rate': '150000',
      'editable': 'amount',
    }),
  ];

  static JsonMap line(
    String key,
    String kind,
    String? amount, [
    JsonMap more = const <String, dynamic>{},
  ]) => <String, dynamic>{
    'key': key,
    'kind': kind,
    'amount': amount,
    'proposed': null,
    'overridden': false,
    ...more,
  };

  JsonMap get _kossi => <String, dynamic>{
    'employee': <String, dynamic>{
      'id': 'm1',
      'firstName': 'Kossi',
      'lastName': 'Mensah',
    },
    'status': status,
    'outdated': outdated,
    'total': total,
    'alerts': alerts,
    'version': 'v1',
    'canValidate': canValidate,
    'canPay': false,
    'payment': status == 'validated' ? _toPay(total) : null,
    'isOwn': false,
  };

  static const JsonMap _sara = <String, dynamic>{
    'employee': <String, dynamic>{
      'id': 'm2',
      'firstName': 'Sara',
      'lastName': 'Bio',
    },
    'status': 'validated',
    'outdated': false,
    'total': '90000',
    'alerts': <JsonMap>[],
    'version': 'v2',
    'canValidate': false,
    'canPay': false,
    'payment': <String, dynamic>{
      'status': 'paid',
      'paid': '90000',
      'remaining': '0',
    },
    'isOwn': false,
  };

  static JsonMap _toPay(String total) => <String, dynamic>{
    'status': 'pending',
    'paid': '0',
    'remaining': total,
  };

  JsonMap get _settings => <String, dynamic>{
    'fourEyes': fourEyes,
    'employeeSeesEstimate': false,
    'overtimeWeeklyHours': 37.5,
    'overtimePercent': null,
  };

  JsonMap get _own => <String, dynamic>{
    'month': _m,
    'currency': 'XOF',
    'total': total,
    'validatedAt': '2026-12-03T09:00:00.000Z',
    'lines': lines,
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/auth/confirm-password') {
      asksPassword = false;
      return (204, null);
    }
    if (r.method != 'GET') {
      if (path.endsWith('/validate') && asksPassword) {
        return (
          403,
          <String, dynamic>{'code': 'password_confirmation_required'},
        );
      }
      if (refusal != null) return refusal!;
    }
    if (path == '/payroll/settings') return (200, _settings);
    if (path == '/payroll/mine') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[if (status == 'validated') _own],
          'estimate': estimate,
        },
      );
    }
    if (path == '/payroll/mine/$_m') return (200, _own);
    if (path.startsWith(_sheet)) {
      return (
        200,
        <String, dynamic>{
          ..._kossi,
          'month': _m,
          'currency': 'XOF',
          'canEdit': canEdit,
          'lines': lines,
          'gap': gap,
          'employerTotal': employerTotal,
          'preparedBy': null,
          'preparedAt': null,
          'validatedBy': status == 'validated' ? 'Awa Koffi' : null,
          'validatedAt': status == 'validated'
              ? '2026-12-03T09:00:00.000Z'
              : null,
        },
      );
    }
    if (path.startsWith('/payroll/months/')) {
      return (
        200,
        <String, dynamic>{
          'month': path.split('/')[3],
          'currency': 'XOF',
          'warnings': warnings,
          'fourEyes': fourEyes,
          'total': '240000',
          'contributions': contributions,
          'items': <JsonMap>[_kossi, _sara],
          'others': <JsonMap>[
            <String, dynamic>{
              'id': 'm3',
              'firstName': 'Paul',
              'lastName': 'Adjei',
            },
          ],
        },
      );
    }
    return (404, <String, dynamic>{'code': 'employee_not_found'});
  });

  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;

  int count(String call) => api.calls.where((String c) => c == call).length;
}

Future<void> _open(
  WidgetTester tester,
  _Server server,
  String location, [
  Set<String> permissions = _manager,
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

/// Texte affiché, espaces insécables compris.
Finder _shows(String text) => find.byWidgetPredicate(
  (Widget w) =>
      w is Text && (w.data ?? '').replaceAll(RegExp(r'\s'), ' ').contains(text),
);

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<AppButton>(
          find.byWidgetPredicate(
            (Widget w) => w is AppButton && w.label == label,
          ),
        )
        .onPressed !=
    null;

void main() {
  test('montants négatifs et saisies sans décimales', () {
    expect(Money.parse('-5000', 'XOF').minorUnits, -5000);
    expect(Money.parse('-0.50', 'EUR').minorUnits, -50);
    expect(Money.typed('12.5', 'EUR', 2).minorUnits, 1250);
    expect(Money.typed('12', 'EUR', 2).minorUnits, 1200);
    expect(Money.typed('150000', 'XOF', 0).minorUnits, 150000);
  });

  testWidgets('mois : total, états, avertissements, personne sans paie', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..warnings = <String>['hours_not_closed']
      ..alerts = <JsonMap>[
        <String, dynamic>{'code': 'hours_pending', 'count': 2},
        <String, dynamic>{'code': 'code_futur'}, // inconnu : ignoré
      ];
    await _open(tester, s, AppRoutes.payMonthPath);
    expect(_shows('240 000 F CFA'), findsOneWidget);
    expect(find.text('1 sur 2'), findsOneWidget);
    expect(find.text('À valider'), findsOneWidget);
    expect(find.text('Payée'), findsOneWidget);
    expect(_shows('2 déclarations d\'heures ne sont pas'), findsOneWidget);
    expect(_shows('ne sont pas clôturées'), findsOneWidget);
    expect(find.text('Paul Adjei'), findsOneWidget);
  });

  testWidgets('valider : confirmation, mot de passe, paies affichées', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..asksPassword = true;
    await _open(tester, s, AppRoutes.payMonthPath);
    await _tap(tester, 'Valider 1 paie');
    expect(_shows('Valider la paie de Kossi Mensah ?'), findsOneWidget);
    expect(_shows('total : 150 000 F CFA'), findsOneWidget);
    await _tap(tester, 'Annuler');
    expect(s.count('POST $_base/validate'), 0);

    await _tap(tester, 'Valider 1 paie');
    await _tap(tester, 'Valider');
    expect(find.text('Confirmez votre mot de passe'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'le-bon',
    );
    await _tap(tester, 'Confirmer');
    expect(s.count('POST $_base/validate'), 2);
    // Seule la paie validable part, avec l'empreinte de ce qui était affiché.
    expect(s.sent('POST $_base/validate'), <String, dynamic>{
      'items': <JsonMap>[
        <String, dynamic>{'employeeId': 'm1', 'version': 'v1'},
      ],
    });
  });

  testWidgets('paie changée entre-temps : motif affiché, écran relu', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..refusal = (409, <String, dynamic>{'code': 'pay_changed'});
    await _open(tester, s, AppRoutes.payMonthPath);
    final int before = s.count('GET $_base');
    await _tap(tester, 'Valider 1 paie');
    await _tap(tester, 'Valider');
    expect(_shows('Des données viennent de changer'), findsOneWidget);
    expect(s.count('GET $_base'), before + 1);
  });

  testWidgets('double validation : signaler comme prête, sans valider', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..fourEyes = true
      ..canValidate = false;
    await _open(tester, s, AppRoutes.payMonthPath);
    expect(find.text('Valider 1 paie'), findsNothing);
    expect(_shows('Une autre personne autorisée'), findsNothing);
    await _tap(tester, 'Signaler 1 paie comme prête');
    expect(s.sent('POST $_base/prepare')['items'], <JsonMap>[
      <String, dynamic>{'employeeId': 'm1', 'version': 'v1'},
    ]);
    s.status = 'prepared';
    await _open(tester, s, AppRoutes.payMonthPath);
    expect(_shows('Une autre personne autorisée'), findsOneWidget);
    expect(find.text('Signaler 1 paie comme prête'), findsNothing);
  });

  testWidgets('paie incomplète : ni validation ni préparation', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..fourEyes = true
      ..canValidate = false
      ..alerts = <JsonMap>[
        <String, dynamic>{'code': 'quantity_missing'},
      ]
      ..lines = <JsonMap>[
        _Server.line('comp-1', 'compensation', null, <String, dynamic>{
          'type': 'daily',
          'rate': '5000',
          'editable': 'quantity',
        }),
      ];
    await _open(tester, s, _page);
    expect(find.text('À compléter'), findsOneWidget);
    expect(find.text('Signaler comme prête'), findsNothing);
    await _tap(tester, 'À la journée');
    expect(_enabled(tester, 'Enregistrer'), isFalse);
    await tester.enterText(_field('Nombre de jours'), '12,5');
    await tester.pump();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PUT $_sheet/lines/comp-1'), <String, dynamic>{
      'quantity': '12.5',
    });
  });

  testWidgets('modifier un montant : 0 accepté, texte refusé, motif interne', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..lines = <JsonMap>[
        _Server.line('absence-1', 'unpaid_absence', '-15000', <String, dynamic>{
          'type': 'monthly_salary',
          'proposed': '-15000',
          'days': 2,
          'ofDays': 20,
          'editable': 'amount',
        }),
      ];
    await _open(tester, s, _page);
    expect(_shows('2 jours sur 20 jours travaillés'), findsOneWidget);
    expect(_shows('-15 000 F CFA'), findsOneWidget);
    await _tap(tester, 'Absence non payée');
    for (final String bad in <String>['-5', 'abc', "1'; drop", '12,5']) {
      await tester.enterText(_field('Montant (F CFA)'), bad);
      await tester.pump();
      expect(_enabled(tester, 'Enregistrer'), isFalse, reason: bad);
    }
    await tester.enterText(_field('Montant (F CFA)'), '0');
    await tester.enterText(_field('Motif (facultatif)'), 'Accord oral');
    await tester.pump();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PUT $_sheet/lines/absence-1'), <String, dynamic>{
      'amount': '0',
      'reason': 'Accord oral',
    });
  });

  testWidgets('heures : saisies en heures et minutes, retour au calcul', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..lines = <JsonMap>[
        _Server.line('comp-1', 'compensation', '20000', <String, dynamic>{
          'type': 'hourly',
          'rate': '1000',
          'minutes': 1200,
          'proposed': '18000',
          'overridden': true,
          'editable': 'minutes',
        }),
      ];
    await _open(tester, s, _page);
    expect(_shows('20 h · 1 000 F CFA par heure'), findsOneWidget);
    expect(_shows('calculé : 18 000 F CFA'), findsOneWidget);
    await _tap(tester, "À l'heure");
    await tester.enterText(_field('Heures'), '18');
    await tester.enterText(_field('Minutes'), '75');
    await tester.pump();
    expect(_enabled(tester, 'Enregistrer'), isFalse);
    await tester.enterText(_field('Minutes'), '30');
    await tester.pump();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PUT $_sheet/lines/comp-1'), <String, dynamic>{
      'minutes': 1110,
    });
    await _tap(tester, "À l'heure");
    await tester.tap(_shows('Revenir au calcul'));
    await tester.pumpAndSettle();
    expect(s.count('DELETE $_sheet/lines/comp-1'), 1);
  });

  testWidgets('ajouter une avance, retirer une prime', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    s.lines.add(
      _Server.line('extra-abc', 'bonus', '5000', <String, dynamic>{
        'label': 'Prime de panier',
        'editable': 'remove',
      }),
    );
    await _open(tester, s, _page);
    await _tap(tester, 'Ajouter une ligne');
    expect(_enabled(tester, 'Ajouter'), isFalse);
    await _tap(tester, 'Prime');
    await _tap(tester, 'Avance déjà versée');
    expect(_shows('Se retire du total'), findsOneWidget);
    await tester.enterText(_field('Intitulé'), 'Avance du 10');
    await tester.enterText(_field('Montant (F CFA)'), '20 000');
    await tester.pump();
    await _tap(tester, 'Ajouter');
    expect(s.sent('POST $_sheet/extras'), <String, dynamic>{
      'kind': 'advance',
      'label': 'Avance du 10',
      'amount': '20000',
    });
    await _tap(tester, 'Prime de panier');
    await _tap(tester, 'Retirer cette ligne');
    expect(s.count('DELETE $_sheet/extras/abc'), 1);
  });

  testWidgets("régularisation : prise telle quelle, ou écartée", (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    s.lines.add(
      _Server.line('adjust-2026-10', 'adjustment', '-3000', <String, dynamic>{
        'month': '2026-10',
        'proposed': '-3000',
        'editable': 'dismiss',
      }),
    );
    await _open(tester, s, _page);
    await tester.tap(_shows('Régularisation : Octobre 2026'));
    await tester.pumpAndSettle();
    expect(_field('Montant (F CFA)'), findsNothing);
    await _tap(tester, 'Écarter cet écart');
    expect(s.sent('PUT $_sheet/lines/adjust-2026-10'), <String, dynamic>{
      'amount': '0',
    });
  });

  testWidgets(
    "cotisations : retenues, part de l'entreprise à part, modifiables",
    (WidgetTester tester) async {
      final _Server s = _Server()
        ..total = '144000'
        ..employerTotal = '26250';
      s.lines.addAll(<JsonMap>[
        _Server.line('contrib-k1', 'contribution', '-6000', <String, dynamic>{
          'label': 'Caisse de retraite',
          'percent': 4,
          'base': '150000',
          'proposed': '-6000',
          'editable': 'amount',
        }),
        _Server.line(
          'employer-k1',
          'employer_contribution',
          '26250',
          <String, dynamic>{
            'label': 'Caisse de retraite',
            'percent': 17.5,
            'base': '150000',
            'proposed': '26250',
            'editable': 'amount',
          },
        ),
        _Server.line('adjust-2026-10', 'adjustment', '-900', <String, dynamic>{
          'month': '2026-10',
          'proposed': '-900',
          'employee': '900',
          'employer': '0',
          'editable': 'dismiss',
        }),
      ]);
      await _open(tester, s, _page);
      expect(_shows('4 % de 150 000 F CFA'), findsOneWidget);
      expect(_shows('17,5 % de 150 000 F CFA'), findsOneWidget);
      expect(_shows('Dont cotisations retenues : 900 F CFA'), findsOneWidget);
      expect(_shows("Part de l'entreprise, en plus"), findsNothing); // nulle
      expect(_shows('26 250 F CFA en plus du total à payer'), findsOneWidget);
      expect(_shows('144 000 F CFA'), findsOneWidget);

      await tester.tap(find.text('Caisse de retraite').first);
      await tester.pumpAndSettle();
      expect(_shows('Montant à retirer, sans signe'), findsOneWidget);
      await tester.enterText(_field('Montant (F CFA)'), '5000');
      await tester.pump();
      await _tap(tester, 'Enregistrer');
      expect(s.sent('PUT $_sheet/lines/contrib-k1'), <String, dynamic>{
        'amount': '5000',
      });
      await tester.tap(find.text('Caisse de retraite').last);
      await tester.pumpAndSettle();
      expect(_shows("Montant à la charge de l'entreprise"), findsOneWidget);
    },
  );

  testWidgets('mois : total à reverser par cotisation', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..contributions = <JsonMap>[
        <String, dynamic>{
          'id': 'k1',
          'name': 'Caisse de retraite',
          'employee': '9600',
          'employer': '42000',
        },
        <String, dynamic>{
          'id': null,
          'name': null,
          'employee': '-900',
          'employer': '0',
        },
      ];
    await _open(tester, s, AppRoutes.payMonthPath);
    expect(find.text('Cotisations à reverser'), findsOneWidget);
    expect(_shows('51 600 F CFA'), findsOneWidget);
    expect(_shows('Collaborateurs : 9 600 F CFA'), findsOneWidget);
    expect(_shows('Entreprise : 42 000 F CFA'), findsOneWidget);
    expect(find.text('Régularisations'), findsOneWidget);
    expect(_shows('Jobely ne déclare et ne verse rien'), findsOneWidget);
  });

  testWidgets('paie validée : figée, écart annoncé', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..status = 'validated'
      ..canEdit = false
      ..canValidate = false
      ..gap = '-3000'
      ..alerts = <JsonMap>[
        <String, dynamic>{'code': 'changed_since'},
      ];
    await _open(tester, s, _page);
    expect(_shows('un écart de -3 000 F CFA'), findsOneWidget);
    expect(_shows('Validée par Awa Koffi'), findsOneWidget);
    expect(find.text('Ajouter une ligne'), findsNothing);
    expect(find.text('Valider cette paie'), findsNothing);
    await _tap(tester, 'Salaire mensuel');
    expect(find.text('Enregistrer'), findsNothing);
  });

  testWidgets('sa propre paie : consultable, jamais modifiable', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..canEdit = false
      ..canValidate = false;
    await _open(tester, s, _page);
    expect(_shows('pas la modifier'), findsOneWidget);
    expect(find.text('Ajouter une ligne'), findsNothing);
    expect(find.text('Valider cette paie'), findsNothing);
  });

  testWidgets('réglages : majoration facultative, double validation réservée', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    Finder toggle(String label) => find.byWidgetPredicate(
      (Widget w) => w is AppToggleRow && w.label == label,
    );
    await _open(tester, s, AppRoutes.payrollSettingsPath);
    expect(
      tester.widget<AppToggleRow>(toggle('Double validation')).onChanged,
      isNull,
    );
    expect(find.text('37,5'), findsOneWidget);
    final Finder percent = _field(
      'Majoration des heures supplémentaires, en % (facultatif)',
    );
    await tester.enterText(percent, '900');
    await tester.pump();
    expect(_enabled(tester, 'Enregistrer'), isFalse);
    await tester.enterText(percent, '12,5');
    await tester.pump();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PATCH /payroll/settings'), <String, dynamic>{
      'employeeSeesEstimate': false,
      'overtimeWeeklyHours': 37.5,
      'overtimePercent': 12.5,
    });

    await _open(tester, s, AppRoutes.payrollSettingsPath, _owner);
    await tester.tap(
      find.descendant(
        of: toggle('Double validation'),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Enregistrer');
    expect(s.sent('PATCH /payroll/settings')['fourEyes'], isTrue);
    expect(s.sent('PATCH /payroll/settings')['overtimePercent'], isNull);
  });

  testWidgets('ma paie : rien avant validation, puis le détail', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.payrollPath, _self);
    expect(find.text('Aucune paie validée'), findsOneWidget);
    expect(_shows('F CFA'), findsNothing);

    s.status = 'validated';
    await _open(tester, s, AppRoutes.payrollPath, _self);
    await tester.tap(_shows('150 000 F CFA'));
    await tester.pumpAndSettle();
    expect(find.text('Récapitulatif de paie'), findsOneWidget);
    expect(find.text('Salaire mensuel'), findsOneWidget);
    expect(s.api.calls.any((String c) => c.contains('/months/')), isFalse);
  });

  testWidgets('ma paie : estimation annoncée comme telle', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    s.estimate = <String, dynamic>{...s._own, 'validatedAt': null};
    await _open(tester, s, AppRoutes.payrollPath, _self);
    expect(find.text('Estimation'), findsOneWidget);
    expect(_shows('peut changer'), findsOneWidget);
    expect(find.text('Aucune paie validée'), findsNothing);
  });

  testWidgets('sans droit : aucun appel ; adresse fausse : pas de plantage', (
    WidgetTester tester,
  ) async {
    for (final String path in <String>[
      AppRoutes.payMonthPath,
      AppRoutes.payrollSettingsPath,
      _page,
    ]) {
      final _Server s = _Server();
      await _open(tester, s, path, _self);
      expect(
        s.api.calls.where((String c) => c.contains('payroll')),
        isEmpty,
        reason: path,
      );
    }
    final _Server s = _Server();
    await _open(tester, s, '/team/payroll/2026-13/m1');
    expect(find.text('Paie du mois'), findsOneWidget);
    await _open(tester, s, _page, _view); // consultation seule
    expect(find.text('Signaler comme prête'), findsNothing);
  });
}
