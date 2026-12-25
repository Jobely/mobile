import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/domain/security_repository.dart';

class ApiSecurityRepository implements SecurityRepository {
  const ApiSecurityRepository(this._api);

  final ApiClient _api;

  @override
  Future<MfaSetup> startMfa() async {
    final JsonMap json = await _api.post('/me/mfa/setup');
    return MfaSetup(
      secret: json['secret'] as String,
      uri: Uri.parse(json['uri'] as String),
    );
  }

  @override
  Future<List<String>> confirmMfa(String code) async =>
      _codes(await _api.post('/me/mfa/confirm', _body(code)));

  @override
  Future<void> disableMfa(String code) =>
      _api.post('/me/mfa/disable', _body(code));

  @override
  Future<List<String>> renewRecoveryCodes(String code) async =>
      _codes(await _api.post('/me/mfa/recovery-codes', _body(code)));

  static JsonMap _body(String code) => <String, dynamic>{'code': code};

  static List<String> _codes(JsonMap json) =>
      (json['recoveryCodes'] as List<dynamic>).cast<String>();

  @override
  Future<DeviceOverview> loadDevices() async {
    final JsonMap json = await _api.get('/me/devices');
    return DeviceOverview(
      devices: <UserDevice>[
        for (final JsonMap d in (json['devices'] as List<dynamic>).cast())
          UserDevice(
            id: d['id'] as String,
            label: d['label'] as String?,
            company: d['company'] as String?,
            since: _date(d['since'])!,
            lastSeenAt: _date(d['lastSeenAt'])!,
            isCurrent: d['current'] as bool,
          ),
      ],
      logins: <LoginEvent>[
        for (final JsonMap l in (json['logins'] as List<dynamic>).cast())
          LoginEvent(
            id: l['id'] as String,
            outcome: LoginOutcome.values.firstWhere(
              (LoginOutcome o) => o.code == l['kind'],
            ),
            at: _date(l['at'])!,
            label: l['label'] as String?,
            ip: l['ip'] as String?,
          ),
      ],
    );
  }

  @override
  Future<void> disconnectDevice(String id) => _api.delete('/me/devices/$id');

  @override
  Future<void> disconnectOtherDevices() => _api.delete('/me/devices');

  @override
  Future<CompanySecurity> loadCompany() async =>
      _company(await _api.get('/security'));

  @override
  Future<CompanySecurity> setPolicy(MfaPolicy policy) async => _company(
    await _api.put('/security', <String, dynamic>{'mfaRequired': policy.name}),
  );

  @override
  Future<void> resetMember(String employeeId) =>
      _api.post('/security/employees/$employeeId/mfa-reset');

  static CompanySecurity _company(JsonMap json) => CompanySecurity(
    policy: MfaPolicy.values.byName(json['mfaRequired'] as String),
    members: <MemberSecurity>[
      for (final JsonMap m in (json['members'] as List<dynamic>).cast())
        MemberSecurity(
          id: m['id'] as String,
          name: '${m['firstName']} ${m['lastName']}',
          enabled: m['enabled'] as bool,
          deadline: _date(m['deadline']),
          isOwner: m['owner'] as bool,
        ),
    ],
  );

  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();
}
