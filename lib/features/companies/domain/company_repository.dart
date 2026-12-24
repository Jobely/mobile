import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Contrat de gestion des entreprises. Le backend est l'autorité
/// (rattachement du compte à l'entreprise, isolation multi-tenant).
abstract interface class CompanyRepository {
  Future<CompanySetupOptions> loadSetupOptions();

  /// Crée l'entreprise et son propriétaire, puis renvoie la session ouverte.
  Future<AppSession> createCompany(CompanyDraft draft);
}
