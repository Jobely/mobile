import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/home/data/unconfigured_home_repository.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/domain/home_repository.dart';

final Provider<HomeRepository> homeRepositoryProvider =
    Provider<HomeRepository>((Ref ref) => const UnconfiguredHomeRepository());

final FutureProvider<HomeOverview> homeOverviewProvider =
    FutureProvider.autoDispose<HomeOverview>(
      (Ref ref) => ref.read(homeRepositoryProvider).loadOverview(),
      retry: noRetry,
    );
