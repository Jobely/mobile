import 'package:flutter/material.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/session/domain/app_session.dart';

class AppNavDestination {
  const AppNavDestination({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
}

AppNavDestination _home() => AppNavDestination(
  path: AppRoutes.homePath,
  icon: Icons.home_outlined,
  selectedIcon: Icons.home_rounded,
  label: (AppLocalizations l) => l.navHome,
);

AppNavDestination _profile() => AppNavDestination(
  path: AppRoutes.profilePath,
  icon: Icons.person_outline_rounded,
  selectedIcon: Icons.person_rounded,
  label: (AppLocalizations l) => l.navProfile,
);

AppNavDestination _team() => AppNavDestination(
  path: AppRoutes.teamPath,
  icon: Icons.groups_outlined,
  selectedIcon: Icons.groups_rounded,
  label: (AppLocalizations l) => l.navTeam,
);

AppNavDestination _settings() => AppNavDestination(
  path: AppRoutes.settingsPath,
  icon: Icons.settings_outlined,
  selectedIcon: Icons.settings_rounded,
  label: (AppLocalizations l) => l.navSettings,
);

/// Onglets selon le profil de navigation (maquettes 20 à 40). Sans droit de
/// traiter les absences ([reviewsLeave]), l'onglet Congés montre les siennes.
List<AppNavDestination> navDestinationsFor(
  NavProfile profile, {
  bool reviewsLeave = true,
}) {
  switch (profile) {
    case NavProfile.employee:
      return <AppNavDestination>[
        _home(),
        AppNavDestination(
          path: AppRoutes.hoursPath,
          icon: Icons.schedule_outlined,
          selectedIcon: Icons.schedule_rounded,
          label: (AppLocalizations l) => l.navHours,
        ),
        AppNavDestination(
          path: AppRoutes.leavePath,
          icon: Icons.beach_access_outlined,
          selectedIcon: Icons.beach_access_rounded,
          label: (AppLocalizations l) => l.navLeave,
        ),
        AppNavDestination(
          path: AppRoutes.payrollPath,
          icon: Icons.payments_outlined,
          selectedIcon: Icons.payments_rounded,
          label: (AppLocalizations l) => l.navPay,
        ),
        _profile(),
      ];
    case NavProfile.manager:
      return <AppNavDestination>[
        _home(),
        _team(),
        AppNavDestination(
          path: reviewsLeave ? AppRoutes.teamLeavePath : AppRoutes.leavePath,
          icon: Icons.beach_access_outlined,
          selectedIcon: Icons.beach_access_rounded,
          label: (AppLocalizations l) => l.navLeave,
        ),
        AppNavDestination(
          path: AppRoutes.reportsPath,
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          label: (AppLocalizations l) => l.navReports,
        ),
        _profile(),
      ];
    case NavProfile.finance:
      return <AppNavDestination>[
        _home(),
        _team(),
        AppNavDestination(
          path: AppRoutes.payMonthPath,
          icon: Icons.payments_outlined,
          selectedIcon: Icons.payments_rounded,
          label: (AppLocalizations l) => l.navPay,
        ),
        _settings(),
      ];
    case NavProfile.admin:
      return <AppNavDestination>[
        _home(),
        _team(),
        AppNavDestination(
          path: AppRoutes.rolesPath,
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          label: (AppLocalizations l) => l.navRoles,
        ),
        _settings(),
      ];
  }
}
