import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';

String _range(BuildContext context, LocalTime start, LocalTime end) =>
    '${context.formatTime(TimeOfDay(hour: start.hour, minute: start.minute))}'
    ' – ${context.formatTime(TimeOfDay(hour: end.hour, minute: end.minute))}';

/// Écrans 23 et 41 · Mes heures (historique de la semaine, avec état vide).
class HoursHistoryPage extends ConsumerWidget {
  const HoursHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<WeekHours> week = ref.watch(weekHoursProvider);
    final DateTime cursor = ref.watch(weekCursorProvider);
    final WeekCursor cursorNotifier = ref.read(weekCursorProvider.notifier);

    return AppAsyncView<WeekHours>(
      value: week,
      onRetry: () => ref.invalidate(weekHoursProvider),
      builder: (BuildContext _, WeekHours data) => AppTabPage(
        title: l10n.hoursTitle,
        onRefresh: () => ref.refresh(weekHoursProvider.future),
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton(
                tooltip: l10n.hoursPreviousWeek,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: cursorNotifier.previous,
              ),
              Column(
                children: <Widget>[
                  Text(
                    context.formatDateRange(
                      cursor,
                      cursor.add(const Duration(days: 6)),
                    ),
                    style: context.textStyles.titleMedium,
                  ),
                  Text(
                    l10n.hoursTotalDeclared(
                      context.formatDuration(data.declaredMinutes),
                    ),
                    style: context.textStyles.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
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
              height: 320,
              child: AppEmptyState(
                emoji: '🗓️',
                title: l10n.hoursEmptyTitle,
                message: l10n.hoursEmptyMessage,
                actionLabel: l10n.homeDeclareHours,
                onAction: () => context.push(AppRoutes.declareHoursPath),
              ),
            )
          else ...<Widget>[
            AppListCard(
              children: <Widget>[
                for (final TimesheetEntry e in data.entries)
                  AppListRow(
                    title: context.formatWeekdayDayMonthShort(e.date),
                    subtitle:
                        '${_range(context, e.start, e.end)} · ${context.formatDuration(e.durationMinutes)}',
                    trailing: TimesheetStatusBadge(status: e.status),
                    showChevron:
                        e.status == TimesheetStatus.disputed ||
                        e.status == TimesheetStatus.correctionRequested,
                    onTap:
                        e.status == TimesheetStatus.disputed ||
                            e.status == TimesheetStatus.correctionRequested
                        ? () => context.push(AppRoutes.disputeLocation(e.id))
                        : null,
                  ),
              ],
            ),
            AppSpacing.gapLg,
            AppButton(
              label: l10n.homeDeclareHours,
              icon: Icons.add_rounded,
              onPressed: () => context.push(AppRoutes.declareHoursPath),
            ),
          ],
        ],
      ),
    );
  }
}
