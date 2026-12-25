import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';

class UnconfiguredPayrollRepository implements PayrollRepository {
  const UnconfiguredPayrollRepository();

  @override
  Future<PayMonth> loadMonth(DateTime month) => notConfigured();

  @override
  Future<PaySheet> loadSheet(DateTime month, String employeeId) =>
      notConfigured();

  @override
  Future<void> setLine(
    DateTime month,
    String employeeId,
    String key,
    PayLineInput input,
  ) => notConfigured();

  @override
  Future<void> clearLine(DateTime month, String employeeId, String key) =>
      notConfigured();

  @override
  Future<void> addExtra(
    DateTime month,
    String employeeId, {
    required PayLineKind kind,
    required String label,
    required String amount,
  }) => notConfigured();

  @override
  Future<void> prepare(DateTime month, List<PayItem> items) => notConfigured();

  @override
  Future<void> validate(DateTime month, List<PayItem> items) => notConfigured();

  @override
  Future<void> addPayouts(DateTime month, PayoutDraft draft) => notConfigured();

  @override
  Future<void> cancelPayout(
    DateTime month,
    String employeeId,
    String payoutId,
    String reason,
  ) => notConfigured();

  @override
  Future<SharedDocument> recap(
    DateTime month,
    String employeeId,
    String lang,
  ) => notConfigured();

  @override
  Future<SharedDocument> ownRecap(DateTime month, String lang) =>
      notConfigured();

  @override
  Future<SharedDocument> export(
    DateTime month,
    PayExport content,
    String lang,
  ) => notConfigured();

  @override
  Future<PayrollSettings> loadSettings() => notConfigured();

  @override
  Future<void> saveSettings(PayrollSettings settings, {bool? fourEyes}) =>
      notConfigured();

  @override
  Future<OwnPays> loadOwn() => notConfigured();

  @override
  Future<OwnPay> loadOwnMonth(DateTime month) => notConfigured();
}
