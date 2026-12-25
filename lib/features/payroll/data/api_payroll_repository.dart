import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';

class ApiPayrollRepository implements PayrollRepository {
  const ApiPayrollRepository(this._api);

  final ApiClient _api;

  static String _month(DateTime m) => m.toIso8601String().substring(0, 7);
  static String _monthPath(DateTime m) => '/payroll/months/${_month(m)}';
  static String _sheetPath(DateTime m, String id) =>
      '${_monthPath(m)}/employees/$id';

  @override
  Future<PayMonth> loadMonth(DateTime month) async {
    final JsonMap json = await _api.get(_monthPath(month));
    final String currency = json['currency'] as String;
    final List<String> warnings = (json['warnings'] as List<dynamic>).cast();
    return PayMonth(
      month: _date(json['month'])!,
      total: Money.parse(json['total'] as String, currency),
      monthNotEnded: warnings.contains('month_not_ended'),
      hoursNotClosed: warnings.contains('hours_not_closed'),
      fourEyes: json['fourEyes'] as bool,
      paid: _money(json['paid'], currency),
      remaining: _money(json['remaining'], currency),
      items: <PayItem>[
        for (final JsonMap i in (json['items'] as List<dynamic>).cast())
          _item(i, currency),
      ],
      others: <({String id, String name})>[
        for (final JsonMap p in (json['others'] as List<dynamic>).cast())
          (id: p['id'] as String, name: _name(p)),
      ],
      contributions: <ContributionTotal>[
        for (final JsonMap c in (json['contributions'] as List<dynamic>).cast())
          ContributionTotal(
            name: c['name'] as String?,
            employee: Money.parse(c['employee'] as String, currency),
            employer: Money.parse(c['employer'] as String, currency),
          ),
      ],
    );
  }

  @override
  Future<PaySheet> loadSheet(DateTime month, String employeeId) async {
    final JsonMap json = await _api.get(_sheetPath(month, employeeId));
    final String currency = json['currency'] as String;
    return PaySheet(
      item: _item(json, currency),
      month: _date(json['month'])!,
      canEdit: json['canEdit'] as bool,
      lines: _lines(json['lines'], currency),
      payouts: _payouts(json['payouts'], currency),
      employerTotal: _money(json['employerTotal'], currency),
      gap: _money(json['gap'], currency),
      preparedBy: json['preparedBy'] as String?,
      preparedAt: _instant(json['preparedAt']),
      validatedBy: json['validatedBy'] as String?,
      validatedAt: _instant(json['validatedAt']),
    );
  }

  @override
  Future<void> setLine(
    DateTime month,
    String employeeId,
    String key,
    PayLineInput input,
  ) =>
      _api.put('${_sheetPath(month, employeeId)}/lines/$key', <String, dynamic>{
        'amount': ?input.amount,
        'quantity': ?input.quantity,
        'minutes': ?input.minutes,
        'reason': ?input.reason,
      });

  @override
  Future<void> clearLine(DateTime month, String employeeId, String key) {
    const String extra = 'extra-';
    final String path = _sheetPath(month, employeeId);
    return _api.delete(
      key.startsWith(extra)
          ? '$path/extras/${key.substring(extra.length)}'
          : '$path/lines/$key',
    );
  }

  @override
  Future<void> addExtra(
    DateTime month,
    String employeeId, {
    required PayLineKind kind,
    required String label,
    required String amount,
  }) => _api.post('${_sheetPath(month, employeeId)}/extras', <String, dynamic>{
    'kind': kind.code,
    'label': label,
    'amount': amount,
  });

  @override
  Future<void> prepare(DateTime month, List<PayItem> items) =>
      _api.post('${_monthPath(month)}/prepare', _seen(items));

  @override
  Future<void> validate(DateTime month, List<PayItem> items) =>
      _api.post('${_monthPath(month)}/validate', _seen(items));

  static JsonMap _seen(List<PayItem> items) => <String, dynamic>{
    'items': <JsonMap>[
      for (final PayItem i in items)
        <String, dynamic>{'employeeId': i.employeeId, 'version': i.version},
    ],
  };

  @override
  Future<void> addPayouts(DateTime month, PayoutDraft draft) =>
      _api.post('${_monthPath(month)}/payouts', <String, dynamic>{
        'items': <JsonMap>[
          for (final ({PayItem item, Money amount}) i in draft.items)
            <String, dynamic>{
              'employeeId': i.item.employeeId,
              // Ce qui est affiché : refusé si un versement a été noté depuis.
              'remaining': AppFormatters.plainAmount(i.item.payment!.remaining),
              'amount': AppFormatters.plainAmount(i.amount),
            },
        ],
        'paidOn': draft.paidOn.toIso8601String().substring(0, 10),
        'method': draft.method.code,
        'reference': ?draft.reference,
      });

  @override
  Future<void> cancelPayout(
    DateTime month,
    String employeeId,
    String payoutId,
    String reason,
  ) => _api.post(
    '${_sheetPath(month, employeeId)}/payouts/$payoutId/cancel',
    <String, dynamic>{'reason': reason},
  );

  @override
  Future<SharedDocument> recap(
    DateTime month,
    String employeeId,
    String lang,
  ) => _api.download(
    '${_sheetPath(month, employeeId)}/recap',
    query: <String, String>{'lang': lang},
  );

  @override
  Future<SharedDocument> ownRecap(DateTime month, String lang) => _api.download(
    '/payroll/mine/${_month(month)}/recap',
    query: <String, String>{'lang': lang},
  );

  @override
  Future<SharedDocument> export(
    DateTime month,
    PayExport content,
    String lang,
  ) => _api.download(
    '${_monthPath(month)}/export',
    query: <String, String>{'content': content.name, 'lang': lang},
  );

  @override
  Future<PayrollSettings> loadSettings() async {
    final JsonMap json = await _api.get('/payroll/settings');
    return PayrollSettings(
      fourEyes: json['fourEyes'] as bool,
      employeeSeesEstimate: json['employeeSeesEstimate'] as bool,
      overtimeWeeklyHours: (json['overtimeWeeklyHours'] as num).toDouble(),
      overtimePercent: _double(json['overtimePercent']),
    );
  }

  @override
  Future<void> saveSettings(PayrollSettings settings, {bool? fourEyes}) =>
      _api.patch('/payroll/settings', <String, dynamic>{
        'employeeSeesEstimate': settings.employeeSeesEstimate,
        'overtimeWeeklyHours': settings.overtimeWeeklyHours,
        'overtimePercent': settings.overtimePercent,
        'fourEyes': ?fourEyes,
      });

  @override
  Future<OwnPays> loadOwn() async {
    final JsonMap json = await _api.get('/payroll/mine');
    final JsonMap? estimate = json['estimate'] as JsonMap?;
    return OwnPays(
      items: <OwnPay>[
        for (final JsonMap i in (json['items'] as List<dynamic>).cast())
          _own(i),
      ],
      estimate: estimate == null ? null : _own(estimate),
    );
  }

  @override
  Future<OwnPay> loadOwnMonth(DateTime month) async =>
      _own(await _api.get('/payroll/mine/${_month(month)}'));

  // ------------------------------------------------------------------ lecture
  static OwnPay _own(JsonMap json) {
    final String currency = json['currency'] as String;
    return OwnPay(
      month: _date(json['month'])!,
      total: Money.parse(json['total'] as String, currency),
      validatedAt: _instant(json['validatedAt']),
      payment: _payment(json['payment'], currency),
      payouts: _payouts(json['payouts'], currency),
      lines: _lines(json['lines'] ?? const <dynamic>[], currency),
    );
  }

  static PayItem _item(JsonMap json, String currency) {
    final JsonMap person = json['employee'] as JsonMap;
    return PayItem(
      employeeId: person['id'] as String,
      name: _name(person),
      status: PayStatus.values.byName(json['status'] as String),
      outdated: json['outdated'] as bool,
      total: Money.parse(json['total'] as String, currency),
      version: json['version'] as String,
      canValidate: json['canValidate'] as bool,
      payment: _payment(json['payment'], currency),
      canPay: json['canPay'] as bool,
      alerts: <PayAlert>[
        for (final JsonMap a in (json['alerts'] as List<dynamic>).cast())
          if (PayAlertKind.tryParse(a['code'] as String) case final kind?)
            PayAlert(kind, a['count'] as int? ?? 0),
      ],
    );
  }

  static PayPayment? _payment(Object? json, String currency) => json is! JsonMap
      ? null
      : PayPayment(
          status: PaymentStatus.values.byName(json['status'] as String),
          paid: Money.parse(json['paid'] as String, currency),
          remaining: Money.parse(json['remaining'] as String, currency),
        );

  /// Absents de la liste de ses paies : lus dans le détail.
  static List<Payout> _payouts(Object? json, String currency) => <Payout>[
    for (final JsonMap p in (json as List<dynamic>? ?? <dynamic>[]).cast())
      Payout(
        id: p['id'] as String?,
        paidOn: DateTime.parse(p['paidOn'] as String),
        amount: Money.parse(p['amount'] as String, currency),
        method: PayoutMethod.parse(p['method'] as String),
        reference: p['reference'] as String?,
        by: p['by'] as String?,
        at: _instant(p['at']),
        cancelled: switch (p['cancelled']) {
          final JsonMap c => (
            reason: c['reason'] as String,
            by: c['by'] as String?,
            at: _instant(c['at'])!,
          ),
          _ => null,
        },
        canCancel: p['canCancel'] as bool? ?? false,
      ),
  ];

  static List<PayLine> _lines(Object? json, String currency) => <PayLine>[
    for (final JsonMap l in (json! as List<dynamic>).cast())
      PayLine(
        key: l['key'] as String,
        kind: PayLineKind.parse(l['kind'] as String),
        type: l['type'] == null
            ? null
            : CompensationType.parse(l['type'] as String),
        label: l['label'] as String?,
        amount: _money(l['amount'], currency),
        proposed: _money(l['proposed'], currency),
        overridden: l['overridden'] as bool? ?? false,
        editable: l['editable'] == null
            ? null
            : PayLineField.values.byName(l['editable'] as String),
        rate: _money(l['rate'], currency),
        minutes: l['minutes'] as int?,
        quantity: l['quantity'] == null
            ? null
            : double.parse(l['quantity'] as String),
        days: _double(l['days']),
        ofDays: _double(l['ofDays']),
        percent: _double(l['percent']),
        base: _money(l['base'], currency),
        employee: _money(l['employee'], currency),
        employer: _money(l['employer'], currency),
        month: _date(l['month']),
        agreed: _money(l['agreed'], currency),
        alreadyPaid: _money(l['alreadyPaid'], currency),
        reason: l['reason'] as String?,
      ),
  ];

  static String _name(JsonMap p) => '${p['firstName']} ${p['lastName']}';
  static double? _double(Object? v) => (v as num?)?.toDouble();
  static Money? _money(Object? v, String currency) =>
      v == null ? null : Money.parse(v as String, currency);

  /// « 2026-11 » → 1er novembre 2026.
  static DateTime? _date(Object? month) =>
      month == null ? null : DateTime.parse('$month-01');
  static DateTime? _instant(Object? v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();
}
