import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/document_sharer.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_text_field.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

const Set<String> _view = <String>{
  AppPermissions.employeesView,
  AppPermissions.payrollEstimateView,
};
const Set<String> _finance = <String>{
  ..._view,
  AppPermissions.payrollValidate,
  AppPermissions.payrollExport,
  AppPermissions.paymentsTrack,
};
const Set<String> _self = <String>{AppPermissions.payrollView};

final DateTime _month = DateTime(DateTime.now().year, DateTime.now().month - 1);
final String _m = _month.toIso8601String().substring(0, 7);
final String _today = DateTime.now().toIso8601String().substring(0, 10);
final String _base = '/payroll/months/$_m';
final String _page = AppRoutes.paySheetLocation(_month, 'm1');

SharedDocument _document(String name, String type) =>
    (name: name, mimeType: type, bytes: Uint8List.fromList(<int>[37, 80]));

/// Serveur fictif : deux paies validées, celle de Kossi versée en partie.
class _Server {
  bool canPay = true;
  bool asksPassword = false;
  (int, JsonMap)? refusal;
  JsonMap payment = <String, dynamic>{
    'status': 'partial',
    'paid': '50000',
    'remaining': '100000',
  };
  List<JsonMap> payouts = <JsonMap>[
    <String, dynamic>{
      'id': 'p1',
      'paidOn': '$_m-28',
      'amount': '50000',
      'method': 'mobile_money',
      'reference': 'TX-1',
      'by': 'Awa Koffi',
      'at': '$_m-28T10:00:00.000Z',
      'cancelled': null,
      'canCancel': true,
    },
  ];
  final List<SharedDocument> shared = <SharedDocument>[];

  JsonMap _item(String id, String first, String last, JsonMap payment) =>
      <String, dynamic>{
        'employee': <String, dynamic>{
          'id': id,
          'firstName': first,
          'lastName': last,
        },
        'status': 'validated',
        'outdated': false,
        'total': '150000',
        'alerts': <JsonMap>[],
        'version': 'v',
        'canValidate': false,
        'payment': payment,
        'canPay': canPay && payment['status'] != 'paid',
        'isOwn': false,
      };

  JsonMap get _kossi => _item('m1', 'Kossi', 'Mensah', payment);
  JsonMap get _sara => _item('m2', 'Sara', 'Bio', <String, dynamic>{
    'status': 'pending',
    'paid': '0',
    'remaining': '150000',
  });

  static const List<JsonMap> _lines = <JsonMap>[
    <String, dynamic>{
      'key': 'comp-1',
      'kind': 'compensation',
      'type': 'monthly_salary',
      'amount': '150000',
      'proposed': null,
      'overridden': false,
    },
  ];

  JsonMap get _own => <String, dynamic>{
    'month': _m,
    'currency': 'XOF',
    'total': '150000',
    'validatedAt': '2026-12-03T09:00:00.000Z',
    'payment': payment,
    'lines': _lines,
    'payouts': <JsonMap>[
      for (final JsonMap p in payouts)
        <String, dynamic>{
          for (final String k in <String>[
            'paidOn',
            'amount',
            'method',
            'reference',
          ])
            k: p[k],
        },
    ],
  };

  late final FakeApi api = FakeApi((http.Request r) async {
    final String path = r.url.path;
    if (path == '/auth/refresh') return (200, FakeApi.session(1));
    if (path == '/auth/confirm-password') {
      asksPassword = false;
      return (204, null);
    }
    if (refusal != null && (r.method == 'POST' || path.endsWith('/recap'))) {
      return refusal!;
    }
    if (path.endsWith('/recap')) {
      return (200, _document('recapitulatif-paie-$_m.pdf', 'application/pdf'));
    }
    if (path.endsWith('/export')) {
      return asksPassword
          ? (403, <String, dynamic>{'code': 'password_confirmation_required'})
          : (200, _document('paie-detail-$_m.csv', 'text/csv'));
    }
    if (path == '/payroll/settings') {
      return (
        200,
        <String, dynamic>{
          'fourEyes': false,
          'employeeSeesEstimate': false,
          'overtimeWeeklyHours': 40,
          'overtimePercent': null,
        },
      );
    }
    if (path == '/payroll/mine') {
      return (
        200,
        <String, dynamic>{
          'items': <JsonMap>[_own],
          'estimate': null,
        },
      );
    }
    if (path == '/payroll/mine/$_m') return (200, _own);
    if (path.startsWith('$_base/employees/m1')) {
      return (
        200,
        <String, dynamic>{
          ..._kossi,
          'month': _m,
          'currency': 'XOF',
          'canEdit': false,
          'lines': _lines,
          'payouts': payouts,
          'gap': null,
          'employerTotal': null,
          'preparedBy': null,
          'preparedAt': null,
          'validatedBy': 'Awa Koffi',
          'validatedAt': '2026-12-03T09:00:00.000Z',
        },
      );
    }
    return (
      200,
      <String, dynamic>{
        'month': _m,
        'currency': 'XOF',
        'warnings': <String>[],
        'fourEyes': false,
        'total': '300000',
        'paid': '50000',
        'remaining': '250000',
        'contributions': <JsonMap>[],
        'items': <JsonMap>[_kossi, _sara],
        'others': <JsonMap>[],
      },
    );
  });

  JsonMap sent(String call) => jsonDecode(
    api.requests
        .lastWhere((http.Request r) => '${r.method} ${r.url.path}' == call)
        .body,
  ) as JsonMap;

  Iterable<http.Request> to(String call) => api.requests.where(
    (http.Request r) => '${r.method} ${r.url.path}' == call,
  );
}

Future<void> _open(
  WidgetTester tester,
  _Server s,
  String location, [
  Set<String> permissions = _finance,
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
  await tester.ensureVisible(_shows(text).last);
  await tester.tap(_shows(text).last);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (Widget w) => w is AppTextField && w.label == label,
  ),
  matching: find.byType(TextFormField),
);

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
  test("montants envoyés à l'API : exacts, selon la devise", () {
    String plain(int minor, String currency) =>
        AppFormatters.plainAmount(Money(minorUnits: minor, currency: currency));
    expect(plain(150000, 'XOF'), '150000');
    expect(plain(1250, 'EUR'), '12.50');
    expect(plain(5, 'EUR'), '0.05');
    expect(plain(-5, 'EUR'), '-0.05');
  });

  test('document : nom sûr exigé, erreur du serveur traduite', () async {
    FakeApi serving(int status, Object? body) => FakeApi(
      (http.Request r) async => r.url.path == '/auth/refresh'
          ? (200, FakeApi.session(1))
          : (status, body),
    );
    Matcher fails(AppFailureType type) => throwsA(
      isA<AppFailure>().having((AppFailure f) => f.type, 'type', type),
    );
    final SharedDocument ok = await serving(
      200,
      _document('pay.pdf', 'application/pdf'),
    ).client.download('/x');
    expect((ok.name, ok.mimeType), ('pay.pdf', 'application/pdf'));
    for (final Object? bad in <Object?>[
      _document('../../secret.pdf', 'application/pdf'),
      <String, dynamic>{'ok': true},
    ]) {
      await expectLater(
        serving(200, bad).client.download('/x'),
        fails(AppFailureType.unknown),
      );
    }
    await expectLater(
      serving(409, <String, dynamic>{
        'code': 'nothing_to_export',
      }).client.download('/x'),
      fails(AppFailureType.nothingToExport),
    );
  });

  testWidgets('mois : versé, reste, plusieurs versements en une fois', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.payMonthPath);
    expect(find.text('Payée en partie'), findsOneWidget);
    expect(find.text('À payer'), findsOneWidget);
    expect(_shows('250 000 F CFA'), findsOneWidget);

    await _tap(tester, 'Noter les versements');
    expect(_shows("Jobely n'envoie pas d'argent"), findsOneWidget);
    expect(_shows('Total : 250 000 F CFA'), findsOneWidget);
    expect(_enabled(tester, 'Noter comme versé'), isFalse); // moyen à choisir
    await _tap(tester, 'Choisir');
    await _tap(tester, 'Virement');
    await tester.enterText(_field('Référence (facultatif)'), ' VIR-12 ');
    await tester.pump();
    await _tap(tester, 'Noter comme versé');
    // Chacun reçoit son reste, tel qu'il était affiché.
    expect(s.sent('POST $_base/payouts'), <String, dynamic>{
      'items': <JsonMap>[
        <String, dynamic>{
          'employeeId': 'm1',
          'remaining': '100000',
          'amount': '100000',
        },
        <String, dynamic>{
          'employeeId': 'm2',
          'remaining': '150000',
          'amount': '150000',
        },
      ],
      'paidOn': _today,
      'method': 'bank_transfer',
      'reference': 'VIR-12',
    });

    await _tap(tester, 'Noter les versements');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Kossi Mensah'));
    await tester.pumpAndSettle();
    expect(_shows('Total : 150 000 F CFA'), findsOneWidget);
    await _tap(tester, 'Choisir');
    await _tap(tester, 'Espèces');
    await _tap(tester, 'Noter comme versé');
    final JsonMap sent = s.sent('POST $_base/payouts');
    expect((sent['items'] as List<dynamic>).single['employeeId'], 'm2');
    expect(sent.containsKey('reference'), isFalse);
  });

  testWidgets('une paie : montant partiel, jamais plus que le reste', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, _page);
    expect(_shows('Mobile money · TX-1'), findsOneWidget);
    expect(_shows('Reste à verser : 100 000 F CFA'), findsOneWidget);
    await _tap(tester, 'Noter un versement');
    await _tap(tester, 'Choisir');
    await _tap(tester, 'Chèque');
    for (final String bad in <String>['100001', '0', '-5', 'abc', '']) {
      await tester.enterText(_field('Montant (F CFA)'), bad);
      await tester.pump();
      expect(_enabled(tester, 'Noter comme versé'), isFalse, reason: bad);
      expect(
        _shows('Au plus 100 000 F CFA'),
        bad == '100001' ? findsOneWidget : findsNothing,
      );
    }
    await tester.enterText(_field('Montant (F CFA)'), '40 000');
    await tester.pump();
    await _tap(tester, 'Noter comme versé');
    expect(s.sent('POST $_base/payouts')['items'], <JsonMap>[
      <String, dynamic>{
        'employeeId': 'm1',
        'remaining': '100000',
        'amount': '40000',
      },
    ]);
  });

  testWidgets('versement noté entre-temps : refus expliqué, écran relu', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..refusal = (409, <String, dynamic>{'code': 'payment_changed'});
    await _open(tester, s, _page);
    final int before = s.to('GET $_base/employees/m1').length;
    await _tap(tester, 'Noter un versement');
    await _tap(tester, 'Choisir');
    await _tap(tester, 'Espèces');
    await _tap(tester, 'Noter comme versé');
    expect(_shows("Un versement vient d'être noté ou annulé"), findsWidgets);
    expect(s.to('GET $_base/employees/m1').length, before + 1);
  });

  testWidgets('annuler : motif obligatoire, versement toujours visible', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, _page);
    await _tap(tester, 'Mobile money · TX-1');
    expect(_shows("Aucun argent n'est récupéré"), findsOneWidget);
    expect(_enabled(tester, 'Annuler ce versement'), isFalse);
    await tester.enterText(_field('Motif (reste interne)'), 'Saisi deux fois');
    await tester.pump();
    s.payouts = <JsonMap>[
      <String, dynamic>{
        ...s.payouts.single,
        'canCancel': false,
        'cancelled': <String, dynamic>{
          'reason': 'Saisi deux fois',
          'by': 'Awa Koffi',
          'at': '${_today}T10:00:00.000Z',
        },
      },
    ];
    await _tap(tester, 'Annuler ce versement');
    expect(
      s.sent('POST $_base/employees/m1/payouts/p1/cancel'),
      <String, dynamic>{'reason': 'Saisi deux fois'},
    );
    expect(_shows('Annulé par Awa Koffi'), findsOneWidget);
    expect(_shows('Saisi deux fois'), findsOneWidget);
    await _tap(tester, 'Mobile money · TX-1');
    expect(_shows('Annuler ce versement'), findsNothing);
  });

  testWidgets('PDF : partagé ; échec affiché sans rien partager', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, _page);
    await _tap(tester, 'Partager le PDF');
    expect(s.shared.single.name, 'recapitulatif-paie-$_m.pdf');
    expect(
      s.to('GET $_base/employees/m1/recap').single.url.queryParameters,
      <String, String>{'lang': 'fr'},
    );
    s.refusal = (403, <String, dynamic>{'code': 'permission_denied'});
    await _tap(tester, 'Partager le PDF');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(s.shared, hasLength(1));
  });

  testWidgets('export : choix du fichier, puis mot de passe', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()..asksPassword = true;
    await _open(tester, s, AppRoutes.payMonthPath);
    await _tap(tester, 'Exporter pour le comptable');
    expect(_shows('Il contient des salaires'), findsOneWidget);
    await _tap(tester, 'Détail des paies');
    expect(s.shared, isEmpty);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'le-bon',
    );
    await _tap(tester, 'Confirmer');
    expect(s.shared.single.name, 'paie-detail-$_m.csv');
    expect(s.to('GET $_base/export').last.url.queryParameters, <String, String>{
      'content': 'pays',
      'lang': 'fr',
    });
  });

  testWidgets('consultation seule : ni versement, ni document', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server()
      ..canPay = false
      ..payouts.single['canCancel'] = false;
    await _open(tester, s, AppRoutes.payMonthPath, _view);
    expect(_shows('Noter'), findsNothing);
    expect(_shows('Exporter pour le comptable'), findsNothing);
    await _open(tester, s, _page, _view);
    expect(_shows('Noter un versement'), findsNothing);
    expect(_shows('Partager le PDF'), findsNothing);
    await _tap(tester, 'Mobile money · TX-1');
    expect(_shows('Annuler ce versement'), findsNothing);
  });

  testWidgets('ma paie : versements reçus et PDF, rien à modifier', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s, AppRoutes.payrollPath, _self);
    expect(find.text('Payée en partie'), findsOneWidget);
    await _tap(tester, '150 000 F CFA');
    expect(_shows('Mobile money · TX-1'), findsOneWidget);
    expect(_shows('Noté par'), findsNothing);
    await _tap(tester, 'Mobile money · TX-1');
    expect(_shows('Annuler ce versement'), findsNothing);
    await _tap(tester, 'Partager le PDF');
    expect(s.shared, hasLength(1));
    expect(s.to('GET /payroll/mine/$_m/recap'), hasLength(1));

    // Rien de noté : pas de « À payer » inquiétant si l'entreprise n'en tient
    // pas le compte.
    s
      ..payouts = <JsonMap>[]
      ..payment = <String, dynamic>{
        'status': 'pending',
        'paid': '0',
        'remaining': '150000',
      };
    await _open(tester, s, AppRoutes.payrollPath, _self);
    expect(find.text('À payer'), findsNothing);
    await _tap(tester, '150 000 F CFA');
    expect(_shows('Aucun versement noté à ce jour'), findsOneWidget);
  });
}
