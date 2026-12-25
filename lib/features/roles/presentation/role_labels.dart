import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/features/roles/domain/role_models.dart';

extension RoleLabels on AssignableRole {
  String label(AppLocalizations l10n) => switch (this) {
    AssignableRole.hr => l10n.roleHr,
    AssignableRole.payroll => l10n.rolePayroll,
    AssignableRole.finance => l10n.roleFinance,
  };

  /// Ce que cette responsabilité permet, en une phrase.
  String hint(AppLocalizations l10n) => switch (this) {
    AssignableRole.hr => l10n.roleHrHint,
    AssignableRole.payroll => l10n.rolePayrollHint,
    AssignableRole.finance => l10n.roleFinanceHint,
  };
}
