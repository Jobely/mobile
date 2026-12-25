import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/payroll/data/unconfigured_payroll_repository.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';

final Provider<PayrollRepository> payrollRepositoryProvider =
    Provider<PayrollRepository>(
      (Ref ref) => const UnconfiguredPayrollRepository(),
    );

/// Une personne, un mois (son premier jour).
typedef PayKey = ({DateTime month, String employeeId});

/// Mois de paie affiché (par défaut : le mois précédent).
final NotifierProvider<MonthCursor, DateTime> payMonthCursorProvider =
    NotifierProvider.autoDispose<MonthCursor, DateTime>(MonthCursor.new);

final FutureProvider<PayMonth> payMonthProvider =
    FutureProvider.autoDispose<PayMonth>(
      (Ref ref) => ref
          .read(payrollRepositoryProvider)
          .loadMonth(ref.watch(payMonthCursorProvider)),
      retry: noRetry,
    );

final FutureProviderFamily<PaySheet, PayKey> paySheetProvider = FutureProvider
    .autoDispose
    .family<PaySheet, PayKey>(
      (Ref ref, PayKey k) =>
          ref.read(payrollRepositoryProvider).loadSheet(k.month, k.employeeId),
      retry: noRetry,
    );

final FutureProvider<PayrollSettings> payrollSettingsProvider =
    FutureProvider.autoDispose<PayrollSettings>(
      (Ref ref) => ref.read(payrollRepositoryProvider).loadSettings(),
      retry: noRetry,
    );

final FutureProvider<OwnPays> ownPaysProvider =
    FutureProvider.autoDispose<OwnPays>(
      (Ref ref) => ref.read(payrollRepositoryProvider).loadOwn(),
      retry: noRetry,
    );

final FutureProviderFamily<OwnPay, DateTime> ownPayProvider = FutureProvider
    .autoDispose
    .family<OwnPay, DateTime>(
      (Ref ref, DateTime month) =>
          ref.read(payrollRepositoryProvider).loadOwnMonth(month),
      retry: noRetry,
    );

class PayrollController extends AsyncActionNotifier {
  /// Échec de la dernière action, pour redemander le mot de passe si besoin.
  Object? get failure => state.error;

  Future<bool> setLine(PayKey k, String key, PayLineInput input) => _do(
    (PayrollRepository r) => r.setLine(k.month, k.employeeId, key, input),
  );

  Future<bool> clearLine(PayKey k, String key) =>
      _do((PayrollRepository r) => r.clearLine(k.month, k.employeeId, key));

  Future<bool> addExtra(
    PayKey k, {
    required PayLineKind kind,
    required String label,
    required String amount,
  }) => _do(
    (PayrollRepository r) => r.addExtra(
      k.month,
      k.employeeId,
      kind: kind,
      label: label,
      amount: amount,
    ),
  );

  Future<bool> prepare(DateTime month, List<PayItem> items) =>
      _do((PayrollRepository r) => r.prepare(month, items));

  Future<bool> validate(DateTime month, List<PayItem> items) =>
      _do((PayrollRepository r) => r.validate(month, items));

  Future<bool> addPayouts(DateTime month, PayoutDraft draft) =>
      _do((PayrollRepository r) => r.addPayouts(month, draft));

  Future<bool> cancelPayout(PayKey k, String payoutId, String reason) => _do(
    (PayrollRepository r) =>
        r.cancelPayout(k.month, k.employeeId, payoutId, reason),
  );

  Future<bool> saveSettings(PayrollSettings settings, {bool? fourEyes}) => _do(
    (PayrollRepository r) => r.saveSettings(settings, fourEyes: fourEyes),
  );

  Future<bool> _do(Future<void> Function(PayrollRepository) action) async {
    final bool? ok = await run<bool>(() async {
      await action(ref.read(payrollRepositoryProvider));
      return true;
    });
    if (!ref.mounted) return ok ?? false;
    // Après un refus aussi : la paie a pu changer entre-temps.
    ref
      ..invalidate(payMonthProvider)
      ..invalidate(paySheetProvider)
      ..invalidate(payrollSettingsProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<PayrollController, void> payrollControllerProvider =
    AsyncNotifierProvider.autoDispose<PayrollController, void>(
      PayrollController.new,
    );

/// PDF et CSV préparés par le serveur. À part de [PayrollController] : un échec
/// ne concerne pas la paie affichée.
class PayDocumentController extends AsyncActionNotifier {
  Object? get failure => state.error;

  /// `null` en cas d'échec.
  Future<SharedDocument?> load(
    Future<SharedDocument> Function(PayrollRepository) load,
  ) => run<SharedDocument>(() => load(ref.read(payrollRepositoryProvider)));
}

final AsyncNotifierProvider<PayDocumentController, void>
payDocumentControllerProvider =
    AsyncNotifierProvider.autoDispose<PayDocumentController, void>(
      PayDocumentController.new,
    );
