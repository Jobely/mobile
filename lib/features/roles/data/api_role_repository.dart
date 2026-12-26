import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

class ApiRoleRepository implements RoleRepository {
  const ApiRoleRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<RoleType>> loadRoles() async {
    final JsonMap json = await _api.get('/roles');
    return <RoleType>[
      for (final JsonMap t in _maps(json['items']))
        RoleType(
          id: t['id'] as String,
          code: t['code'] as String,
          name: t['name'] as String,
          extent: RoleExtent.values.byName(t['extent'] as String),
          builtIn: t['builtIn'] as bool,
          active: t['active'] as bool,
          rights: <RoleRight>{
            // Un droit plus récent que cette version de l'application est ignoré.
            for (final RoleRight r in RoleRight.values)
              if ((t['rights'] as List<dynamic>).contains(r.name)) r,
          },
          holders: <RoleHolder>[
            for (final JsonMap h in _maps(t['holders']))
              RoleHolder(
                employeeId: h['id'] as String,
                name: _person(h).name,
                groups: <GroupRef>[
                  for (final JsonMap g in _maps(h['groups']))
                    (id: g['id'] as String, name: g['name'] as String),
                ],
              ),
          ],
        ),
    ];
  }

  @override
  Future<void> saveType({
    required String name,
    required Set<RoleRight> rights,
    String? id,
  }) => _save('/roles', id, <String, dynamic>{
    'name': name,
    'rights': <String>[
      for (final RoleRight r in RoleRight.values)
        if (rights.contains(r)) r.name,
    ],
  });

  @override
  Future<void> setTypeActive(String id, {required bool active}) =>
      _api.put('/roles/$id/active', <String, dynamic>{'active': active});

  @override
  Future<void> setRoles(String employeeId, RoleChoices choices) =>
      _api.put('/roles/employees/$employeeId', <String, dynamic>{
        'roles': <String>[
          for (final MapEntry<String, Set<String>> c in choices.entries)
            if (c.value.isEmpty) c.key,
        ],
        'groupRoles': <JsonMap>[
          for (final MapEntry<String, Set<String>> c in choices.entries)
            if (c.value.isNotEmpty)
              <String, dynamic>{'code': c.key, 'groupIds': c.value.toList()},
        ],
      });

  @override
  Future<WorkGroups> loadGroups() async {
    final JsonMap json = await _api.get('/groups');
    return WorkGroups(
      leadersActive: json['leadersActive'] as bool,
      items: <WorkGroup>[
        for (final JsonMap g in _maps(json['items']))
          WorkGroup(
            id: g['id'] as String,
            name: g['name'] as String,
            members: _maps(g['members']).map(_person).toList(),
            leaders: _maps(g['leaders']).map(_person).toList(),
          ),
      ],
    );
  }

  @override
  Future<void> saveGroup({
    required String name,
    required Set<String> memberIds,
    required Set<String> leaderIds,
    String? id,
  }) => _save('/groups', id, <String, dynamic>{
    'name': name,
    'memberIds': memberIds.toList(),
    'leaderIds': leaderIds.toList(),
  });

  @override
  Future<void> closeGroup(String id) =>
      _api.post('/groups/$id/archive', const <String, dynamic>{});

  Future<void> _save(String path, String? id, JsonMap body) =>
      id == null ? _api.post(path, body) : _api.put('$path/$id', body);

  static Iterable<JsonMap> _maps(Object? list) =>
      (list! as List<dynamic>).cast<JsonMap>();

  static PersonRef _person(JsonMap p) =>
      (id: p['id'] as String, name: '${p['firstName']} ${p['lastName']}');
}
