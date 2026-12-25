import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/dev/demo/demo_base.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/domain/security_repository.dart';

/// Code accepté en démo : 123456.
class DemoSecurityRepository extends DemoBase implements SecurityRepository {
  DemoSecurityRepository(super.ref);

  MfaPolicy _policy = MfaPolicy.off;
  bool _others = true;

  static const List<String> _codes = <String>[
    'DEMO2-CODE2',
    'DEMO3-CODE3',
    'DEMO4-CODE4',
    'DEMO5-CODE5',
  ];

  void _check(String code) {
    if (code != '123456') throw const AppFailure(AppFailureType.invalidCode);
  }

  @override
  Future<MfaSetup> startMfa() => simulate(
    () => MfaSetup(
      secret: 'JBSWY3DPEHPK3PXP',
      uri: Uri.parse('otpauth://totp/Jobely:demo?secret=JBSWY3DPEHPK3PXP'),
    ),
  );

  @override
  Future<List<String>> confirmMfa(String code) => simulate(() {
    _check(code);
    return _codes;
  });

  @override
  Future<void> disableMfa(String code) => simulate(() => _check(code));

  @override
  Future<List<String>> renewRecoveryCodes(String code) => confirmMfa(code);

  @override
  Future<DeviceOverview> loadDevices() => simulate(() {
    final DateTime now = DateTime.now();
    return DeviceOverview(
      devices: <UserDevice>[
        UserDevice(
          id: 'd1',
          label: 'Google Pixel 9',
          since: now.subtract(const Duration(days: 12)),
          lastSeenAt: now,
          isCurrent: true,
        ),
        if (_others)
          UserDevice(
            id: 'd2',
            label: 'iPhone 15',
            since: now.subtract(const Duration(days: 40)),
            lastSeenAt: now.subtract(const Duration(days: 2)),
          ),
      ],
      logins: <LoginEvent>[
        LoginEvent(
          id: 'l1',
          outcome: LoginOutcome.passwordRefused,
          at: now.subtract(const Duration(days: 1)),
          label: 'Google Pixel 9',
        ),
      ],
    );
  });

  @override
  Future<void> disconnectDevice(String id) => simulate(() => _others = false);

  @override
  Future<void> disconnectOtherDevices() => simulate(() => _others = false);

  @override
  Future<CompanySecurity> loadCompany() => simulate(
    () => CompanySecurity(
      policy: _policy,
      members: const <MemberSecurity>[
        MemberSecurity(
          id: 'e1',
          name: 'Jean Martin',
          enabled: true,
          isOwner: true,
        ),
        MemberSecurity(id: 'e2', name: 'Sophie Laurent', enabled: true),
        MemberSecurity(id: 'e3', name: 'Amina Koffi', enabled: false),
      ],
    ),
    permission: 'roles.manage',
  );

  @override
  Future<CompanySecurity> setPolicy(MfaPolicy policy) {
    _policy = policy;
    return loadCompany();
  }

  @override
  Future<void> resetMember(String employeeId) => simulate(() {});
}
