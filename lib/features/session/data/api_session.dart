import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Profil et droits de la session, tels que décidés par le serveur (`GET /me`).
Future<AppSession> loadApiSession(ApiClient api) async =>
    sessionFromJson(await api.get('/me'));

AppSession sessionFromJson(JsonMap json) {
  final JsonMap user = json['user'] as JsonMap;
  final JsonMap company = json['company'] as JsonMap;
  final JsonMap? employee = json['employee'] as JsonMap?;
  final JsonMap? mfa = json['mfa'] as JsonMap?;
  final String? deadline = mfa?['deadline'] as String?;
  final JsonMap? deletion = json['deletion'] as JsonMap?;
  final String email = user['email'] as String;
  final String firstName = employee?['firstName'] as String? ?? '';
  return AppSession(
    userId: user['id'] as String,
    companyId: company['id'] as String,
    firstName: firstName,
    displayName: employee == null
        ? email
        : '$firstName ${employee['lastName']}',
    roleLabel: employee?['jobTitle'] as String? ?? '',
    teamName: company['displayName'] as String,
    permissions: (json['permissions'] as List<dynamic>).cast<String>().toSet(),
    seesOthers:
        (json['permissionGrants'] as List<dynamic>? ?? const <dynamic>[])
            .cast<JsonMap>()
            .any(
              (JsonMap g) =>
                  g['code'] == AppPermissions.employeesView &&
                  g['scopeRule'] != 'self',
            ),
    billingRestricted: !(json['subscriptionActive'] as bool),
    passwordChangeRequired: json['passwordChangeRequired'] as bool? ?? false,
    email: email,
    emailVerified: user['emailVerified'] as bool? ?? true,
    mfa: mfa == null
        ? const MfaStatus()
        : MfaStatus(
            enabled: mfa['enabled'] as bool,
            recoveryCodesLeft: mfa['recoveryCodesLeft'] as int,
            deadline: deadline == null
                ? null
                : DateTime.parse(deadline).toLocal(),
            setupRequired: mfa['setupRequired'] as bool,
          ),
    deletion: deletion == null
        ? null
        : (
            at: DateTime.parse(deletion['at'] as String).toLocal(),
            mine: deletion['mine'] as bool,
          ),
  );
}
