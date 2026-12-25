import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/domain/audit_repository.dart';

class ApiAuditRepository implements AuditRepository {
  const ApiAuditRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuditPageData> load({AuditCategory? category, String? cursor}) async {
    final JsonMap json = await _api.get(
      '/audit',
      query: <String, String>{'category': ?category?.name, 'cursor': ?cursor},
    );
    return AuditPageData(
      items: <AuditEntry>[
        for (final JsonMap e in (json['items'] as List<dynamic>).cast())
          AuditEntry(
            id: e['id'] as String,
            action: e['action'] as String,
            at: DateTime.parse(e['at'] as String).toLocal(),
            category: AuditCategory.values.asNameMap()[e['category']],
            denied: e['outcome'] == 'denied',
            actor: _name(e['actor']),
            about: _name(e['about']),
          ),
      ],
      nextCursor: json['nextCursor'] as String?,
    );
  }

  static String? _name(Object? person) =>
      person is JsonMap ? '${person['firstName']} ${person['lastName']}' : null;
}
