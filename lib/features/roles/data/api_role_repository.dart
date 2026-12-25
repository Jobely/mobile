import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

class ApiRoleRepository implements RoleRepository {
  const ApiRoleRepository(this._api);

  final ApiClient _api;

  @override
  Future<RoleHolders> loadRoles() async => _parse(await _api.get('/roles'));

  @override
  Future<RoleHolders> setRoles(
    String employeeId,
    Set<AssignableRole> roles,
  ) async => _parse(
    await _api.put('/roles/employees/$employeeId', <String, dynamic>{
      'roles': <String>[for (final AssignableRole r in roles) r.code],
    }),
  );

  static RoleHolders _parse(JsonMap json) {
    final Map<String, List<RoleHolder>> byCode = <String, List<RoleHolder>>{
      for (final JsonMap r in (json['items'] as List<dynamic>).cast())
        r['code'] as String: <RoleHolder>[
          for (final JsonMap h in (r['holders'] as List<dynamic>).cast())
            RoleHolder(
              employeeId: h['id'] as String,
              name: '${h['firstName']} ${h['lastName']}',
            ),
        ],
    };
    return <AssignableRole, List<RoleHolder>>{
      for (final AssignableRole r in AssignableRole.values)
        r: byCode[r.code] ?? const <RoleHolder>[],
    };
  }
}
