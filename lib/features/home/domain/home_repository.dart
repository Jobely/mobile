import 'package:jobely/features/home/domain/home_models.dart';

abstract interface class HomeRepository {
  Future<HomeOverview> loadOverview();
}
