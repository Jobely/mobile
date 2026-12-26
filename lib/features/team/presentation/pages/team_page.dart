import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_card_grid.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_shortcut_grid.dart';
import 'package:jobely/core/widgets/app_stat_tile.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/features/team/presentation/widgets/team_hours_section.dart';
import 'package:jobely/features/team/presentation/widgets/team_members_card.dart';

/// Écran 30 · Mon équipe : chiffres du jour, collaborateurs, heures à contrôler
/// et outils de gestion. Des icônes seulement, jamais d'emoji.
class TeamPage extends ConsumerStatefulWidget {
  const TeamPage({super.key});

  @override
  ConsumerState<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends ConsumerState<TeamPage> {
  final GlobalKey _hoursKey = GlobalKey();
  bool _showWaiting = false;

  void _goToHours() {
    setState(() => _showWaiting = false);
    final BuildContext? target = _hoursKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: AppDurations.medium);
    }
  }

  Future<void> _refresh({required bool hours}) async {
    ref
      ..invalidate(membersProvider)
      ..invalidate(teamOverviewProvider);
    ref.read(leaveRevisionProvider.notifier).bump();
    try {
      await (hours
          ? ref.read(teamOverviewProvider.future)
          : ref.read(membersProvider.future));
    } on Object {
      // L'échec s'affiche dans la page, avec un bouton pour réessayer.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Consulter les fiches n'implique pas de contrôler les heures.
    final bool hours = ref.can(AppPermissions.attendanceReview);
    final bool leaves = ref.can(AppPermissions.leaveReview);
    final int? toReview = hours
        ? ref.watch(teamOverviewProvider).value?.pendingCount
        : null;
    final int? toDecide = leaves ? ref.watch(leaveTodoProvider).value : null;
    final Set<String>? absent = leaves
        ? _absentToday(ref.watch(teamAbsencesProvider).value)
        : null;
    final List<AppShortcut> tools = _tools(context);

    return AppTabPage(
      title: l10n.teamTitle,
      onRefresh: () => _refresh(hours: hours),
      children: <Widget>[
        if (hours || leaves) ...<Widget>[
          AppCardGrid(
            children: <Widget>[
              if (hours)
                AppStatTile(
                  icon: Icons.fact_check_outlined,
                  value: toReview,
                  label: l10n.teamHoursToReview,
                  tone: _tone(toReview, AppTone.info),
                  onTap: _goToHours,
                ),
              if (leaves) ...<Widget>[
                AppStatTile(
                  icon: Icons.beach_access_outlined,
                  value: toDecide,
                  label: l10n.teamLeavesToDecide,
                  tone: _tone(toDecide, AppTone.warning),
                  onTap: () => context.go(AppRoutes.teamLeavePath),
                ),
                AppStatTile(
                  icon: Icons.event_busy_outlined,
                  value: absent?.length,
                  label: l10n.teamAbsentToday,
                  onTap: () => context.go(AppRoutes.teamLeavePath),
                ),
              ],
            ],
          ),
          AppSpacing.gapMd,
        ],
        if (ref.can(AppPermissions.employeesView))
          TeamMembersCard(absentIds: absent ?? const <String>{}),
        if (hours) ...<Widget>[
          AppSpacing.gapXl,
          TeamHoursSection(
            key: _hoursKey,
            showWaiting: _showWaiting,
            onShowWaiting: (bool v) => setState(() => _showWaiting = v),
          ),
        ],
        if (tools.isNotEmpty) ...<Widget>[
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.teamManageTitle),
          AppShortcutGrid(items: tools),
        ],
      ],
    );
  }

  /// Vert quand il ne reste rien à faire, neutre tant que c'est inconnu.
  static AppTone _tone(int? count, AppTone todo) => switch (count) {
    null => AppTone.neutral,
    0 => AppTone.success,
    _ => todo,
  };

  static Set<String>? _absentToday(List<LeaveRequest>? absences) {
    if (absences == null) return null;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return <String>{
      for (final LeaveRequest r in absences)
        if (!r.start.isAfter(today) && !r.end.isBefore(today)) r.employeeId,
    };
  }

  List<AppShortcut> _tools(BuildContext context) {
    final l10n = context.l10n;
    return <AppShortcut>[
      if (ref.can(AppPermissions.organizationManage))
        AppShortcut(
          icon: Icons.supervisor_account_outlined,
          label: l10n.groupsTitle,
          onTap: () => context.push(AppRoutes.groupsPath),
        ),
      if (ref.can(AppPermissions.attendanceClosePeriod))
        AppShortcut(
          icon: Icons.event_available_outlined,
          label: l10n.closingTitle,
          onTap: () => context.push(AppRoutes.monthClosingPath),
        ),
      if (ref.can(AppPermissions.leaveReview))
        AppShortcut(
          icon: Icons.event_busy_outlined,
          label: l10n.teamLeaveTitle,
          onTap: () => context.go(AppRoutes.teamLeavePath),
        ),
      if (ref.can(AppPermissions.payrollEstimateView)) ...<AppShortcut>[
        AppShortcut(
          icon: Icons.receipt_long_outlined,
          label: l10n.payMonthTitle,
          onTap: () => context.go(AppRoutes.payMonthPath),
        ),
        AppShortcut(
          icon: Icons.payments_outlined,
          label: l10n.compensationsTitle,
          onTap: () => context.go(AppRoutes.compensationsPath),
        ),
      ],
      if (ref.can(AppPermissions.projectsManage))
        AppShortcut(
          icon: Icons.category_outlined,
          label: l10n.workCategoriesTitle,
          onTap: () => context.push(AppRoutes.workCategoriesPath),
        ),
      if (ref.can(AppPermissions.leaveManageTypes))
        AppShortcut(
          icon: Icons.tune_rounded,
          label: l10n.leaveSettingsTitle,
          onTap: () => context.push(AppRoutes.leaveSettingsPath),
        ),
      if (ref.can(AppPermissions.dataRequestsManage))
        AppShortcut(
          icon: Icons.edit_note_rounded,
          label: l10n.dataTeamTitle,
          onTap: () => context.push(AppRoutes.dataRequestsPath),
        ),
    ];
  }
}
