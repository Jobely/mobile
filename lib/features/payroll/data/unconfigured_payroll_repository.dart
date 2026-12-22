import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';

class UnconfiguredPayrollRepository implements PayrollRepository {
  const UnconfiguredPayrollRepository();

  @override
  Future<PayrollEstimate> loadEstimate() => notConfigured();

  @override
  Future<List<Payslip>> loadPayslips() => notConfigured();

  @override
  Future<Uri> requestPayslipDownload(String payslipId) => notConfigured();

  @override
  Future<PayrollRun> loadRun() => notConfigured();

  @override
  Future<void> validateRun(String runId) => notConfigured();
}
