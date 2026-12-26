import 'package:flutter/material.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/features/roles/domain/role_models.dart';

extension RoleRightLabels on RoleRight {
  String label(AppLocalizations l10n) => switch (this) {
    RoleRight.hours => l10n.roleRightHours,
    RoleRight.leave => l10n.roleRightLeave,
    RoleRight.employees => l10n.roleRightEmployees,
    RoleRight.activities => l10n.roleRightActivities,
    RoleRight.invite => l10n.roleRightInvite,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    RoleRight.hours => l10n.roleRightHoursHint,
    RoleRight.leave => l10n.roleRightLeaveHint,
    RoleRight.employees => l10n.roleRightEmployeesHint,
    RoleRight.activities => l10n.roleRightActivitiesHint,
    RoleRight.invite => l10n.roleRightInviteHint,
  };
}

extension RoleLabels on RoleType {
  IconData get icon => switch (code) {
    RoleType.teamLeader => Icons.groups_outlined,
    'hr_manager' => Icons.badge_outlined,
    'payroll_manager' => Icons.payments_outlined,
    'finance_manager' => Icons.account_balance_outlined,
    _ => Icons.verified_user_outlined,
  };

  /// Ce que cette responsabilité permet, en une phrase.
  String hint(AppLocalizations l10n) => switch (code) {
    RoleType.teamLeader => l10n.roleTeamLeaderHint,
    'hr_manager' => l10n.roleHrHint,
    'payroll_manager' => l10n.rolePayrollHint,
    'finance_manager' => l10n.roleFinanceHint,
    _ => <String>[for (final RoleRight r in rights) r.label(l10n)].join(' · '),
  };
}

extension GroupNames on Iterable<GroupRef> {
  String get joined => map((GroupRef g) => g.name).join(', ');
}

/// « Awa Diallo, Kossi Mensah et 3 autres ».
String shortNames(AppLocalizations l10n, List<String> names) {
  const int max = 4;
  return names.length <= max
      ? names.join(', ')
      : l10n.roleNamesMore(names.length - max, names.take(max).join(', '));
}

extension PeopleNames on List<PersonRef> {
  String names(AppLocalizations l10n) =>
      shortNames(l10n, <String>[for (final PersonRef p in this) p.name]);
}
