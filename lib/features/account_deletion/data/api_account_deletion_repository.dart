import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/account_deletion/domain/account_deletion.dart';

class ApiAccountDeletionRepository implements AccountDeletionRepository {
  const ApiAccountDeletionRepository(this._api);

  static const String _path = '/me/deletion';

  final ApiClient _api;

  @override
  Future<AccountDeletion> load() async {
    final JsonMap json = await _api.get(_path);
    return AccountDeletion(
      days: json['days'] as int,
      plannedAt: _date(json['plannedAt']),
      companies: <DeletedCompany>[
        for (final JsonMap c
            in (json['companies'] as List<dynamic>).cast<JsonMap>())
          DeletedCompany(
            name: c['name'] as String,
            people: c['people'] as int,
            keepsInvoices: c['keepsInvoices'] as bool,
          ),
      ],
    );
  }

  @override
  Future<DateTime?> request() async {
    final JsonMap json = await _api.post(_path);
    if (json['status'] == 'planned') return _date(json['plannedAt']);
    await _api.closeSession();
    return null;
  }

  @override
  Future<void> cancel() => _api.delete(_path);

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();
}
