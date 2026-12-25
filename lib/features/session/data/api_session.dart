import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Profil et droits de la session, tels que décidés par le serveur (`GET /me`).
Future<AppSession> loadApiSession(ApiClient api) async =>
    sessionFromJson(await api.get('/me'));

AppSession sessionFromJson(JsonMap json) {
  final JsonMap user = json['user'] as JsonMap;
  final JsonMap company = json['company'] as JsonMap;
  final JsonMap? employee = json['employee'] as JsonMap?;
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
    billingRestricted: !(json['subscriptionActive'] as bool),
    passwordChangeRequired: json['passwordChangeRequired'] as bool? ?? false,
    email: email,
    emailVerified: user['emailVerified'] as bool? ?? true,
  );
}
