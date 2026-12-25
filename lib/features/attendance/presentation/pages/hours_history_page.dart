import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';

/// Écrans 23 et 41 · Mes heures (historique de la semaine, avec état vide).
class HoursHistoryPage extends ConsumerWidget {
  const HoursHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView<WeekHours>(
    value: ref.watch(weekHoursProvider(null)),
    onRetry: () => ref.invalidate(weekHoursProvider),
    builder: (BuildContext _, WeekHours data) => AppTabPage(
      title: context.l10n.hoursTitle,
      onRefresh: () => ref.refresh(weekHoursProvider(null).future),
      children: <Widget>[
        WeekHoursView(
          data: data,
          canDeclare: ref.can(AppPermissions.attendanceSubmit),
          emptyMessage: context.l10n.hoursEmptyMessage,
          declareLocation: AppRoutes.declareHoursPath,
        ),
      ],
    ),
  );
}

/// Heures d'un collaborateur, pour son responsable, les RH ou le propriétaire.
class MemberHoursPage extends ConsumerWidget {
  const MemberHoursPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView<WeekHours>(
    value: ref.watch(weekHoursProvider(employeeId)),
    scaffoldStates: true,
    onRetry: () => ref.invalidate(weekHoursProvider),
    builder: (BuildContext _, WeekHours data) => AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.employeeLocation(employeeId)),
      title: context.l10n.memberHoursTitle,
      subtitle: ref.watch(employeeFileProvider(employeeId)).value?.name,
      children: <Widget>[
        WeekHoursView(
          data: data,
          canDeclare: ref.can(AppPermissions.attendanceReview),
          emptyMessage: context.l10n.memberHoursEmpty,
          declareLocation: AppRoutes.declareForLocation(employeeId),
        ),
      ],
    ),
  );
}

/// Semaine affichée, navigation et déclarations.
class WeekHoursView extends ConsumerWidget {
  const WeekHoursView({
    required this.data,
    required this.canDeclare,
    required this.emptyMessage,
    required this.declareLocation,
    super.key,
  });

  final WeekHours data;
  final bool canDeclare;
  final String emptyMessage;
  final String declareLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final DateTime cursor = ref.watch(weekCursorProvider);
    final WeekCursor cursorNotifier = ref.read(weekCursorProvider.notifier);
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
              tooltip: l10n.hoursPreviousWeek,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: cursorNotifier.previous,
            ),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    context.formatDateRange(
                      cursor,
                      DateTime(cursor.year, cursor.month, cursor.day + 6),
                    ),
                    textAlign: TextAlign.center,
                    style: context.textStyles.titleMedium,
                  ),
                  Text(
                    l10n.hoursTotalDeclared(
                      context.formatDuration(data.declaredMinutes),
                    ),
                    textAlign: TextAlign.center,
                    style: context.textStyles.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.hoursNextWeek,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: cursorNotifier.next,
            ),
          ],
        ),
        AppSpacing.gapLg,
        if (data.entries.isEmpty)
          SizedBox(
            height: 220,
            child: AppEmptyState(
              emoji: '🗓️',
              title: l10n.hoursEmptyTitle,
              message: emptyMessage,
            ),
          )
        else
          AppListCard(
            children: <Widget>[
              for (final TimesheetEntry e in data.entries)
                AppListRow(
                  title: context.formatWeekdayDayMonthShort(e.date),
                  subtitle:
                      '${context.formatHoursRange(e.start, e.end, endsNextDay: e.endsNextDay)}'
                      ' · ${context.formatDuration(e.durationMinutes)}',
                  trailing: TimesheetStatusBadge.entry(e),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
                ),
            ],
          ),
        if (canDeclare) ...<Widget>[
          AppSpacing.gapLg,
          AppButton(
            label: l10n.declareTitle,
            icon: Icons.add_rounded,
            onPressed: () => context.push(declareLocation),
          ),
        ],
      ],
    );
  }
}
