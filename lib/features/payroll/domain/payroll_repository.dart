import 'package:jobely/features/payroll/domain/payroll_models.dart';

abstract interface class PayrollRepository {
  Future<PayrollEstimate> loadEstimate();

  Future<List<Payslip>> loadPayslips();

  /// Chaque consultation et téléchargement est journalisé côté serveur.
  Future<Uri> requestPayslipDownload(String payslipId);

  Future<PayrollRun> loadRun();

  /// Exige une authentification renforcée ; aucun paiement avant validation.
  Future<void> validateRun(String runId);
}
