import 'package:jobely/features/companies/domain/company_setup.dart';

/// Contrat de gestion des entreprises. Le backend est l'autorité
/// (rattachement du compte à l'entreprise, isolation multi-tenant).
abstract interface class CompanyRepository {
  Future<CompanySetupOptions> loadSetupOptions();

  Future<void> createCompany(CompanyDraft draft);
}
