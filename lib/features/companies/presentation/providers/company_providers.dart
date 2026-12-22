import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/companies/data/unconfigured_company_repository.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';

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
    final bool? ok = await run<bool>(() async {
      await ref.read(companyRepositoryProvider).createCompany(draft);
      return true;
    });
    return ok ?? false;
  }
}

final AsyncNotifierProvider<CreateCompanyController, void>
createCompanyControllerProvider =
    AsyncNotifierProvider.autoDispose<CreateCompanyController, void>(
      CreateCompanyController.new,
    );
