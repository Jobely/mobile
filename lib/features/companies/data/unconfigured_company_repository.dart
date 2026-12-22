import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';

/// Implémentation temporaire : échoue explicitement, ne simule jamais un succès.
class UnconfiguredCompanyRepository implements CompanyRepository {
  const UnconfiguredCompanyRepository();

  static const AppFailure _failure = AppFailure(AppFailureType.notConfigured);

  @override
  Future<CompanySetupOptions> loadSetupOptions() =>
      Future<CompanySetupOptions>.error(_failure);

  @override
  Future<void> createCompany(CompanyDraft draft) =>
      Future<void>.error(_failure);
}
