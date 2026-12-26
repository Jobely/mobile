import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/domain/personal_data_repository.dart';

class ApiPersonalDataRepository implements PersonalDataRepository {
  const ApiPersonalDataRepository(this._api);

  final ApiClient _api;

  @override
  Future<SharedDocument> export(String lang) =>
      _api.download('/me/export', query: <String, String>{'lang': lang});

  @override
  Future<OwnDataRequests> loadOwn() async =>
      _own(await _api.get('/me/data-requests'));

  @override
  Future<OwnDataRequests> create({
    FileField? field,
    String? value,
    String? message,
  }) async => _own(
    await _api.post('/me/data-requests', <String, dynamic>{
      if (field != null) ...<String, dynamic>{
        'field': field.name,
        'value': value,
      },
      'message': ?message,
    }),
  );

  @override
  Future<OwnDataRequests> withdraw(String id) async =>
      _own(await _api.post('/me/data-requests/$id/withdraw'));

  @override
  Future<List<TeamDataRequest>> loadTeam({required bool closed}) async {
    final JsonMap json = await _api.get(
      '/data-requests',
      query: <String, String>{'state': closed ? 'closed' : 'open'},
    );
    return <TeamDataRequest>[
      for (final JsonMap r in (json['items'] as List<dynamic>).cast<JsonMap>())
        _team(r),
    ];
  }

  @override
  Future<int> countToHandle() async =>
      (await _api.get('/data-requests/todo'))['open'] as int;

  @override
  Future<void> accept(String id, {String? answer}) => _api.post(
    '/data-requests/$id/accept',
    <String, dynamic>{'answer': ?answer},
  );

  @override
  Future<void> refuse(String id, String reason) => _api.post(
    '/data-requests/$id/refuse',
    <String, dynamic>{'answer': reason},
  );

  static OwnDataRequests _own(JsonMap json) {
    final JsonMap file = json['file'] as JsonMap;
    return OwnDataRequests(
      file: <FileField, String?>{
        for (final FileField f in FileField.values) f: file[f.name] as String?,
      },
      items: <DataRequest>[
        for (final JsonMap r
            in (json['items'] as List<dynamic>).cast<JsonMap>())
          _request(r),
      ],
    );
  }

  static TeamDataRequest _team(JsonMap json) {
    final JsonMap e = json['employee'] as JsonMap;
    return TeamDataRequest(
      request: _request(json),
      employeeId: e['id'] as String,
      employeeName: '${e['firstName']} ${e['lastName']}',
      archived: e['archived'] as bool,
      own: json['own'] as bool,
      canDecide: json['canDecide'] as bool,
      current: json['current'] as String?,
    );
  }

  static DataRequest _request(JsonMap json) => DataRequest(
    id: json['id'] as String,
    field: FileField.fromCode(json['field']),
    value: json['value'] as String?,
    message: json['message'] as String?,
    status: switch (json['status']) {
      'in_progress' => DataRequestStatus.inProgress,
      'fulfilled' => DataRequestStatus.fulfilled,
      'rejected' => DataRequestStatus.rejected,
      'withdrawn' => DataRequestStatus.withdrawn,
      _ => DataRequestStatus.received,
    },
    receivedAt: _date(json['receivedAt'])!,
    dueAt: _date(json['dueAt'])!,
    closedAt: _date(json['closedAt']),
    answer: json['answer'] as String?,
    handledBy: json['handledBy'] as String?,
  );

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();
}
