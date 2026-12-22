import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/domain/home_repository.dart';

class UnconfiguredHomeRepository implements HomeRepository {
  const UnconfiguredHomeRepository();

  @override
  Future<HomeOverview> loadOverview() => notConfigured();
}
