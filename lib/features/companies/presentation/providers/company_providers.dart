import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/companies/data/unconfigured_company_repository.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// À surcharger avec l'implémentation réelle (API).
final Provider<CompanyRepository> companyRepositoryProvider =
    Provider<CompanyRepository>(
      (Ref ref) => const UnconfiguredCompanyRepository(),
    );

final FutureProvider<CompanySetupOptions> companySetupOptionsProvider =
    FutureProvider.autoDispose<CompanySetupOptions>(
      (Ref ref) => ref.read(companyRepositoryProvider).loadSetupOptions(),
      retry: noRetry,
    );

class CreateCompanyController extends AsyncActionNotifier {
  Future<bool> submit(CompanyDraft draft) async {
    final AppSession? session = await run<AppSession>(
      () => ref.read(companyRepositoryProvider).createCompany(draft),
    );
    if (session == null) return false;
    ref.read(sessionProvider.notifier).signedIn(session);
    return true;
  }
}

final AsyncNotifierProvider<CreateCompanyController, void>
createCompanyControllerProvider =
    AsyncNotifierProvider.autoDispose<CreateCompanyController, void>(
      CreateCompanyController.new,
    );
