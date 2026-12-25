import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/domain/contribution_repository.dart';

class UnconfiguredContributionRepository implements ContributionRepository {
  const UnconfiguredContributionRepository();

  @override
  Future<Contributions> load() => notConfigured();

  @override
  Future<void> create(ContributionDraft draft) => notConfigured();

  @override
  Future<void> change(String id, ContributionDraft draft) => notConfigured();

  @override
  Future<void> end(String id, DateTime from) => notConfigured();
}
