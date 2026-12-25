import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';

/// Déclarations d'une même personne ; chacune ouvre son détail.
class HoursList extends StatelessWidget {
  const HoursList({required this.entries, super.key});

  final List<TimesheetEntry> entries;

  @override
  Widget build(BuildContext context) => AppListCard(
    children: <Widget>[
      for (final TimesheetEntry e in entries)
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
  );
}
