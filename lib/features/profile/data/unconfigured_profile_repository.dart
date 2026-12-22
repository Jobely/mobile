import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/domain/profile_repository.dart';

class UnconfiguredProfileRepository implements ProfileRepository {
  const UnconfiguredProfileRepository();

  @override
  Future<ProfileOverview> loadProfile() => notConfigured();

  @override
  Future<void> setTwoFactor({required bool enabled}) => notConfigured();

  @override
  Future<void> setBiometric({required bool enabled}) => notConfigured();

  @override
  Future<void> requestDataExport() => notConfigured();
}
