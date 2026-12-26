import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/legal/data/api_legal_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/data/api_session.dart';
import 'package:jobely/features/session/domain/app_session.dart';

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<SignInResult> signIn({
    required String email,
    required String password,
    String? code,
    String? companyId,
  }) async {
    final JsonMap session = await _api.public(
      'POST',
      '/auth/login',
      body: <String, dynamic>{
        'email': email,
        'password': password,
        'code': ?code,
        'companyId': ?companyId,
      },
    );
    switch (session['status']) {
      case 'mfa_required':
        return const SecondFactorRequired();
      case 'company_selection_required':
        return CompanyChoiceRequired(<CompanyChoice>[
          for (final JsonMap c
              in (session['companies'] as List<dynamic>).cast())
            (id: c['companyId'] as String, name: c['displayName'] as String),
        ]);
      case 'authenticated':
        await _api.openSession(session);
        return SignedIn(await loadApiSession(_api));
      default:
        throw const AppFailure(AppFailureType.unknown);
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) => _sendingCode(
    () => _api.public(
      'POST',
      '/auth/password-reset',
      body: <String, dynamic>{'email': email},
    ),
  );

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final JsonMap json = await _api.public(
      'POST',
      '/auth/password-reset/verify',
      body: <String, dynamic>{'email': email, 'code': code},
    );
    return json['resetToken'] as String;
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) => _api.public(
    'POST',
    '/auth/password-reset/complete',
    body: <String, dynamic>{
      'resetToken': resetToken,
      'newPassword': newPassword,
    },
  );

  @override
  Future<InvitationPreview> loadInvitation(String token) async {
    if (token.isEmpty) {
      throw const AppFailure(AppFailureType.invitationInvalid);
    }
    final JsonMap json = await _api.public(
      'POST',
      '/invitations/preview',
      body: <String, dynamic>{'token': token},
    );
    return InvitationPreview(
      companyName: json['companyName'] as String,
      email: json['email'] as String,
      accountExists: json['accountExists'] as bool,
      legal: (
        terms: json['termsVersion'] as String,
        privacy: json['privacyPolicyVersion'] as String,
      ),
    );
  }

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) async {
    await _api.openSession(
      await _api.public(
        'POST',
        '/invitations/accept',
        body: <String, dynamic>{
          'token': token,
          'password': password,
          ...legalVersionsToJson(legal),
          'code': ?code,
        },
      ),
    );
    return loadNewSession(_api);
  }

  @override
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  }) async {
    await _api.post('/auth/change-password', <String, dynamic>{
      'currentPassword': ?current,
      'newPassword': newPassword,
    });
    return loadNewSession(_api);
  }

  @override
  Future<void> confirmPassword(String password) => _api.post(
    '/auth/confirm-password',
    <String, dynamic>{'password': password},
  );

  @override
  Future<String> sendEmailCode({String? newEmail}) => _sendingCode(() async {
    final JsonMap json = await _api.post('/me/email/code', <String, dynamic>{
      'email': ?newEmail,
    });
    return json['email'] as String;
  });

  @override
  Future<void> confirmEmail(String code) =>
      _api.post('/me/email/verify', <String, dynamic>{'code': code});

  /// Envoi non configuré : le message habituel propose de partager un lien, ce
  /// qui est sans objet pour un code.
  Future<T> _sendingCode<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on AppFailure catch (e) {
      if (e.type != AppFailureType.emailNotSent) rethrow;
      throw const AppFailure(AppFailureType.notConfigured);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _api.closeSession();
    }
  }

  @override
  Future<AppSession?> restoreSession() async {
    if (!await _api.hasSession()) return null;
    try {
      return await loadApiSession(_api);
    } on AppFailure catch (e) {
      if (e.type == AppFailureType.sessionExpired) return null;
      rethrow;
    }
  }
}

/// Le compte vient d'être créé, ou son mot de passe changé : si le profil ne peut
/// pas être lu, recommencer l'opération échouerait. L'utilisateur est invité à se connecter.
Future<AppSession> loadNewSession(ApiClient api) async {
  try {
    return await loadApiSession(api);
  } on AppFailure {
    throw const AppFailure(AppFailureType.signInAgain);
  }
}
