import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/domain/contribution_repository.dart';

class ApiContributionRepository implements ContributionRepository {
  const ApiContributionRepository(this._api);

  final ApiClient _api;

  static const String _path = '/payroll/contributions';

  @override
  Future<Contributions> load() async {
    final JsonMap json = await _api.get(_path);
    final String currency = json['currency'] as String;
    return Contributions(
      currency: currency,
      items: <Contribution>[
        for (final JsonMap i in (json['items'] as List<dynamic>).cast())
          _item(i, currency),
      ],
    );
  }

  @override
  Future<void> create(ContributionDraft draft) =>
      _api.post(_path, _body(draft));

  @override
  Future<void> change(String id, ContributionDraft draft) =>
      _api.post('$_path/$id/changes', _body(draft));

  @override
  Future<void> end(String id, DateTime from) =>
      _api.post('$_path/$id/end', <String, dynamic>{'from': _month(from)});

  static JsonMap _body(ContributionDraft d) => <String, dynamic>{
    'name': d.name,
    'mode': d.mode.name,
    'employee': ?d.employee,
    'employer': ?d.employer,
    'ceiling': ?d.ceiling,
    'types': <String>[for (final CompensationType t in d.types) t.code],
    'includeBonuses': d.includeBonuses,
    'excluded': d.excluded,
    'from': _month(d.from),
  };

  static Contribution _item(JsonMap json, String currency) {
    final List<JsonMap> rows = (json['history'] as List<dynamic>).cast();
    final List<ContributionVersion> history = <ContributionVersion>[
      for (final JsonMap v in rows) _version(v, currency),
    ];
    // La version appliquée est la première de l'historique à sa date d'effet.
    final JsonMap? current = json['current'] as JsonMap?;
    final int at = current == null
        ? -1
        : rows.indexWhere((JsonMap v) => v['from'] == current['from']);
    final String? endedFrom = json['endedFrom'] as String?;
    return Contribution(
      id: json['id'] as String,
      history: history,
      current: at < 0 ? null : history[at],
      endedFrom: endedFrom == null ? null : _date(endedFrom),
      neverApplied: json['neverApplied'] as bool,
    );
  }

  static ContributionVersion _version(JsonMap v, String currency) =>
      ContributionVersion(
        from: _date(v['from'] as String),
        name: v['name'] as String,
        mode: ContributionMode.values.byName(v['mode'] as String),
        employee: v['employee'] as String?,
        employer: v['employer'] as String?,
        ceiling: v['ceiling'] == null
            ? null
            : Money.parse(v['ceiling'] as String, currency),
        types: <CompensationType>[
          for (final String t in (v['types'] as List<dynamic>).cast())
            CompensationType.parse(t),
        ],
        includeBonuses: v['includeBonuses'] as bool,
        excluded: <PersonRef>[
          for (final JsonMap p in (v['excluded'] as List<dynamic>).cast())
            (id: p['id'] as String, name: '${p['firstName']} ${p['lastName']}'),
        ],
        by: v['by'] as String?,
      );

  static String _month(DateTime m) => m.toIso8601String().substring(0, 7);
  static DateTime _date(String month) => DateTime.parse('$month-01');
}
