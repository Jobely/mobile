import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/payroll/data/unconfigured_payroll_repository.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';

final Provider<PayrollRepository> payrollRepositoryProvider =
    Provider<PayrollRepository>(
      (Ref ref) => const UnconfiguredPayrollRepository(),
    );

final FutureProvider<PayrollEstimate> payrollEstimateProvider =
    FutureProvider.autoDispose<PayrollEstimate>(
      (Ref ref) => ref.read(payrollRepositoryProvider).loadEstimate(),
      retry: noRetry,
    );

final FutureProvider<List<Payslip>> payslipsProvider =
    FutureProvider.autoDispose<List<Payslip>>(
      (Ref ref) => ref.read(payrollRepositoryProvider).loadPayslips(),
      retry: noRetry,
    );

final FutureProvider<PayrollRun> payrollRunProvider =
    FutureProvider.autoDispose<PayrollRun>(
      (Ref ref) => ref.read(payrollRepositoryProvider).loadRun(),
      retry: noRetry,
    );

class PayslipDownloadController extends AsyncActionNotifier {
  Future<Uri?> request(String payslipId) => run<Uri>(
    () => ref.read(payrollRepositoryProvider).requestPayslipDownload(payslipId),
  );
}

final AsyncNotifierProvider<PayslipDownloadController, void>
payslipDownloadControllerProvider =
    AsyncNotifierProvider.autoDispose<PayslipDownloadController, void>(
      PayslipDownloadController.new,
    );

class ValidatePayrollController extends AsyncActionNotifier {
  Future<bool> validate(String runId) async {
    final bool? ok = await run<bool>(() async {
      await ref.read(payrollRepositoryProvider).validateRun(runId);
      return true;
    });
    if (ok ?? false) ref.invalidate(payrollRunProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<ValidatePayrollController, void>
validatePayrollControllerProvider =
    AsyncNotifierProvider.autoDispose<ValidatePayrollController, void>(
      ValidatePayrollController.new,
    );
