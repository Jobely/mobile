import 'package:flutter/widgets.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';

extension FileFieldLabels on FileField {
  String label(AppLocalizations l10n) => switch (this) {
    FileField.firstName => l10n.firstNameLabel,
    FileField.lastName => l10n.lastNameLabel,
    FileField.jobTitle => l10n.dataFieldJobTitle,
    FileField.workEmail => l10n.dataFieldWorkEmail,
    FileField.workPhone => l10n.dataFieldWorkPhone,
    FileField.employeeNumber => l10n.dataFieldEmployeeNumber,
    FileField.hiredOn => l10n.dataFieldHiredOn,
  };

  /// Valeur lisible ; `null` si elle n'est pas renseignée.
  String? format(BuildContext context, String? value) {
    if (value == null || this != FileField.hiredOn) return value;
    return context.formatDate(DateTime.parse(value));
  }
}

extension DataRequestLabels on DataRequest {
  String title(AppLocalizations l10n) =>
      field?.label(l10n) ?? l10n.dataFieldOther;

  (String, AppTone) badge(AppLocalizations l10n) => switch (status) {
    DataRequestStatus.received ||
    DataRequestStatus.inProgress => (l10n.dataStatusPending, AppTone.warning),
    DataRequestStatus.fulfilled => (
      field == null ? l10n.dataStatusHandled : l10n.dataStatusAccepted,
      AppTone.success,
    ),
    DataRequestStatus.rejected => (l10n.dataStatusRefused, AppTone.error),
    DataRequestStatus.withdrawn => (l10n.dataStatusWithdrawn, AppTone.neutral),
  };
}
