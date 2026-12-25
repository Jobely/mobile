import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/compensation_repository.dart';

class UnconfiguredCompensationRepository implements CompensationRepository {
  const UnconfiguredCompensationRepository();

  @override
  Future<List<MemberPay>> loadMembers() => notConfigured();

  @override
  Future<MemberCompensation> load(String employeeId) => notConfigured();

  @override
  Future<void> add(String employeeId, CompensationDraft draft) =>
      notConfigured();

  @override
  Future<void> change(
    String employeeId,
    String compensationId, {
    required String amount,
    required DateTime effectiveFrom,
    String? reason,
  }) => notConfigured();

  @override
  Future<void> end(
    String employeeId,
    String compensationId,
    DateTime? endedOn,
  ) => notConfigured();
}
