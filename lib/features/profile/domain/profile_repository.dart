import 'package:jobely/features/profile/domain/profile_models.dart';

abstract interface class ProfileRepository {
  Future<ProfileOverview> loadProfile();

  Future<void> setTwoFactor({required bool enabled});

  Future<void> setBiometric({required bool enabled});

  /// Export RGPD des données personnelles (traité par le serveur).
  Future<void> requestDataExport();
}
