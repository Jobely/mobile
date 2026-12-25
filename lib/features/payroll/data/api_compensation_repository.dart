import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/compensation_repository.dart';

class ApiCompensationRepository implements CompensationRepository {
  const ApiCompensationRepository(this._api);

  final ApiClient _api;

  static const String _path = '/payroll/compensations';

  @override
  Future<List<MemberPay>> loadMembers() async {
    final JsonMap json = await _api.get(_path);
    return <MemberPay>[
      for (final JsonMap e in (json['items'] as List<dynamic>).cast())
        MemberPay(
          employeeId: e['id'] as String,
          name: '${e['firstName']} ${e['lastName']}',
          jobTitle: e['jobTitle'] as String?,
          types: <CompensationType>[
            for (final String t in (e['types'] as List<dynamic>).cast())
              CompensationType.parse(t),
          ],
        ),
    ];
  }

  @override
  Future<MemberCompensation> load(String employeeId) async {
    final JsonMap json = await _api.get('$_path/$employeeId');
    final JsonMap e = json['employee'] as JsonMap;
    return MemberCompensation(
      employeeId: e['id'] as String,
      name: '${e['firstName']} ${e['lastName']}',
      currency: json['currency'] as String,
      canEdit: json['canEdit'] as bool,
      items: <Compensation>[
        for (final JsonMap i in (json['items'] as List<dynamic>).cast())
          _item(i),
      ],
    );
  }

  static Compensation _item(JsonMap json) {
    final String? currency = json['currency'] as String?;
    final JsonMap? current = json['current'] as JsonMap?;
    final List<JsonMap> history = (json['history'] as List<dynamic>).cast();
    final List<CompensationVersion> versions = <CompensationVersion>[
      for (final JsonMap v in history)
        CompensationVersion(
          effectiveFrom: DateTime.parse(v['effectiveFrom'] as String),
          amount: v['amount'] == null
              ? null
              : Money.parse(v['amount'] as String, currency!),
          reason: v['reason'] as String?,
          by: v['by'] as String?,
        ),
    ];
    // La version appliquée est la plus récemment saisie à sa date d'effet :
    // la première de l'historique portant cette date.
    final int at = current == null
        ? -1
        : history.indexWhere(
            (JsonMap v) => v['effectiveFrom'] == current['effectiveFrom'],
          );
    final String? endedOn = json['endedOn'] as String?;
    return Compensation(
      id: json['id'] as String,
      type: CompensationType.parse(json['type'] as String),
      label: json['label'] as String?,
      startsOn: DateTime.parse(json['startsOn'] as String),
      current: at < 0 ? null : versions[at],
      history: versions,
      endedOn: endedOn == null ? null : DateTime.parse(endedOn),
      neverApplied: json['neverApplied'] as bool,
    );
  }

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Future<void> add(String employeeId, CompensationDraft draft) =>
      _api.post('$_path/$employeeId', <String, dynamic>{
        'type': draft.type.code,
        'effectiveFrom': _day(draft.effectiveFrom),
        'amount': ?draft.amount,
        'label': ?draft.label,
        'reason': ?draft.reason,
      });

  @override
  Future<void> change(
    String employeeId,
    String compensationId, {
    required String amount,
    required DateTime effectiveFrom,
    String? reason,
  }) =>
      _api.post('$_path/$employeeId/$compensationId/changes', <String, dynamic>{
        'amount': amount,
        'effectiveFrom': _day(effectiveFrom),
        'reason': ?reason,
      });

  @override
  Future<void> end(
    String employeeId,
    String compensationId,
    DateTime? endedOn,
  ) => _api.post('$_path/$employeeId/$compensationId/end', <String, dynamic>{
    if (endedOn != null) 'endedOn': _day(endedOn),
  });
}
