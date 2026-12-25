import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/domain/profile_repository.dart';
import 'package:jobely/features/session/data/api_session.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Identité seulement ; la sécurité du compte a son propre dépôt.
class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._api);

  final ApiClient _api;

  @override
  Future<ProfileOverview> loadProfile() async {
    final AppSession session = await loadApiSession(_api);
    return ProfileOverview(
      displayName: session.displayName,
      roleLabel: session.roleLabel,
      teamName: session.teamName,
    );
  }

  @override
  Future<void> setBiometric({required bool enabled}) => notConfigured();

  @override
  Future<void> requestDataExport() => notConfigured();
}
