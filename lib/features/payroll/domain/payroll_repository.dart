import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';

abstract interface class PayrollRepository {
  Future<PayMonth> loadMonth(DateTime month);
  Future<PaySheet> loadSheet(DateTime month, String employeeId);

  Future<void> setLine(
    DateTime month,
    String employeeId,
    String key,
    PayLineInput input,
  );

  /// Revient à la valeur proposée, ou supprime une ligne ajoutée.
  Future<void> clearLine(DateTime month, String employeeId, String key);

  Future<void> addExtra(
    DateTime month,
    String employeeId, {
    required PayLineKind kind,
    required String label,
    required String amount,
  });

  Future<void> prepare(DateTime month, List<PayItem> items);

  /// Exige un mot de passe confirmé. Ne déclenche aucun paiement.
  Future<void> validate(DateTime month, List<PayItem> items);

  /// Note des sommes déjà versées. Jobely n'envoie pas d'argent.
  Future<void> addPayouts(DateTime month, PayoutDraft draft);
  Future<void> cancelPayout(
    DateTime month,
    String employeeId,
    String payoutId,
    String reason,
  );

  /// Récapitulatif PDF d'une paie validée, dans la langue [lang].
  Future<SharedDocument> recap(DateTime month, String employeeId, String lang);
  Future<SharedDocument> ownRecap(DateTime month, String lang);

  /// CSV pour le comptable. Exige un mot de passe confirmé.
  Future<SharedDocument> export(DateTime month, PayExport content, String lang);

  Future<PayrollSettings> loadSettings();
  Future<void> saveSettings(PayrollSettings settings, {bool? fourEyes});

  Future<OwnPays> loadOwn();
  Future<OwnPay> loadOwnMonth(DateTime month);
}
