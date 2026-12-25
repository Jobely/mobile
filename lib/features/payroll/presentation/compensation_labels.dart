import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';

extension CompensationLabels on CompensationType {
  String label(AppLocalizations l10n) => switch (this) {
    CompensationType.monthly => l10n.payTypeMonthly,
    CompensationType.hourly => l10n.payTypeHourly,
    CompensationType.daily => l10n.payTypeDaily,
    CompensationType.mission => l10n.payTypeMission,
    CompensationType.fixed => l10n.payTypeFixed,
    CompensationType.stipend => l10n.payTypeStipend,
    CompensationType.volunteer => l10n.payTypeVolunteer,
  };

  /// Comment le montant du mois sera obtenu.
  String hint(AppLocalizations l10n) => switch (this) {
    CompensationType.monthly => l10n.payTypeMonthlyHint,
    CompensationType.hourly => l10n.payTypeHourlyHint,
    CompensationType.daily => l10n.payTypeDailyHint,
    CompensationType.mission => l10n.payTypeMissionHint,
    CompensationType.fixed => l10n.payTypeFixedHint,
    CompensationType.stipend => l10n.payTypeStipendHint,
    CompensationType.volunteer => l10n.payTypeVolunteerHint,
  };

  /// « 150 000 F CFA par mois ».
  String withUnit(AppLocalizations l10n, String amount) => switch (this) {
    CompensationType.monthly ||
    CompensationType.stipend => l10n.payPerMonth(amount),
    CompensationType.hourly => l10n.payPerHour(amount),
    CompensationType.daily => l10n.payPerDay(amount),
    CompensationType.mission => l10n.payPerMission(amount),
    CompensationType.fixed => l10n.payInTotal(amount),
    CompensationType.volunteer => amount,
  };
}
