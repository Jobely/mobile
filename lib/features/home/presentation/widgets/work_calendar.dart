import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_bar_chart.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';
import 'package:jobely/features/home/domain/month_calendar.dart';
import 'package:jobely/features/home/presentation/providers/calendar_providers.dart';
import 'package:jobely/features/home/presentation/widgets/calendar_legend.dart';
import 'package:jobely/features/home/presentation/widgets/calendar_marks.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/leave_format.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_status_badge.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Accueil d'un collaborateur : son mois en un coup d'œil, le détail du jour
/// choisi, ses heures par semaine, puis la légende.
class WorkCalendar extends ConsumerWidget {
  const WorkCalendar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final DateTime selected = ref.watch(calendarCursorProvider);
    final DateTime month = DateTime(selected.year, selected.month);
    final AsyncValue<WeekHours> hours = ref.watch(calendarHoursProvider(month));

    final bool showAbsences = ref.can(AppPermissions.leaveView);
    final AsyncValue<List<LeaveRequest>>? leaves = showAbsences
        ? ref.watch(leaveRequestsProvider(null))
        : null;
    final AsyncValue<List<LeaveType>>? types = showAbsences
        ? ref.watch(leaveTypesProvider)
        : null;
    // Les semaines visibles débordent parfois sur l'année voisine.
    final List<AsyncValue<List<Holiday>>> holidays =
        <AsyncValue<List<Holiday>>>[
          if (showAbsences)
            for (final int year in <int>{
              MonthCalendar.firstVisible(month).year,
              MonthCalendar.lastVisible(month).year,
            })
              ref.watch(holidaysProvider(year)),
        ];
    final bool absencesFailed = <AsyncValue<Object>?>[
      leaves,
      types,
      ...holidays,
    ].any(_failed);

    final MonthCalendar calendar = MonthCalendar(
      month: month,
      entries: hours.value?.entries ?? const <TimesheetEntry>[],
      leaves: leaves?.value ?? const <LeaveRequest>[],
      holidays: <Holiday>[
        for (final AsyncValue<List<Holiday>> h in holidays)
          ...h.value ?? const <Holiday>[],
      ],
    );
    final List<LeaveType> knownTypes = types?.value ?? const <LeaveType>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MonthCard(calendar: calendar, selected: selected, types: knownTypes),
        if (_failed(hours))
          _LoadWarning(
            message: l10n.calendarHoursFailed,
            onRetry: () => ref.invalidate(calendarHoursProvider(month)),
          ),
        if (absencesFailed)
          _LoadWarning(
            message: l10n.calendarAbsencesFailed,
            onRetry: () => ref
              ..invalidate(leaveRequestsProvider(null))
              ..invalidate(leaveTypesProvider)
              ..invalidate(holidaysProvider),
          ),
        AppSpacing.gapXl,
        _DayDetails(
          day: calendar.day(selected),
          types: knownTypes,
          complete: <AsyncValue<Object>?>[
            hours,
            leaves,
            ...holidays,
          ].every((AsyncValue<Object>? v) => v?.hasValue ?? true),
          onToday: ref.read(calendarCursorProvider.notifier).today,
        ),
        AppSpacing.gapXl,
        if (hours.hasValue)
          _WeeksChart(calendar: calendar)
        else if (hours.isLoading)
          const AppLoader(),
        AppSpacing.gapXl,
        CalendarLegend(showAbsences: showAbsences, types: knownTypes),
      ],
    );
  }

  static bool _failed(AsyncValue<Object>? v) =>
      v != null && v.hasError && !v.isLoading;
}

class _LoadWarning extends StatelessWidget {
  const _LoadWarning({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppBanner(tone: AppTone.warning, message: message),
        AppLink(label: context.l10n.commonRetry, onPressed: onRetry),
      ],
    ),
  );
}

class _MonthCard extends ConsumerStatefulWidget {
  const _MonthCard({
    required this.calendar,
    required this.selected,
    required this.types,
  });

  final MonthCalendar calendar;
  final DateTime selected;
  final List<LeaveType> types;

  @override
  ConsumerState<_MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends ConsumerState<_MonthCard> {
  /// Réduit à la semaine du jour choisi.
  bool _weekOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final CalendarCursor cursor = ref.read(calendarCursorProvider.notifier);
    final DateTime month = widget.calendar.month;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<List<DateTime>> weeks = <List<DateTime>>[
      for (final List<DateTime> w in widget.calendar.weeks)
        if (!_weekOnly || w.contains(widget.selected)) w,
    ];
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tooltip(
                    message: _weekOnly
                        ? l10n.calendarShowMonth
                        : l10n.calendarShowWeek,
                    child: InkWell(
                      borderRadius: AppRadius.smAll,
                      onTap: () => setState(() => _weekOnly = !_weekOnly),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  context.formatMonthYear(month),
                                  style: context.textStyles.titleLarge,
                                ),
                              ),
                            ),
                            Icon(
                              _weekOnly
                                  ? Icons.keyboard_arrow_down_rounded
                                  : Icons.keyboard_arrow_up_rounded,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.closingPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: cursor.previousMonth,
              ),
              IconButton(
                tooltip: l10n.closingNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: cursor.nextMonth,
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              children: <Widget>[
                for (int d = 1; d <= 7; d++)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          context.formatWeekdayShort(d),
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (final List<DateTime> week in weeks)
            Row(
              children: <Widget>[
                for (final DateTime d in week)
                  Expanded(
                    child: _DayCell(
                      day: widget.calendar.day(d),
                      types: widget.types,
                      today: d == today,
                      selected: d == widget.selected,
                      outside: d.month != month.month,
                      onTap: () => cursor.select(d),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.types,
    required this.today,
    required this.selected,
    required this.outside,
    required this.onTap,
  });

  final CalendarDay day;
  final List<LeaveType> types;
  final bool today;
  final bool selected;

  /// Jour d'un mois voisin.
  final bool outside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final LeaveRequest? leave = day.leaves.firstOrNull;
    final HoursMark? mark = day.mark;
    final Color? onSelected = selected ? context.colors.onPrimary : null;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      label: <String>[
        context.formatWeekdayDayMonth(day.date),
        if (today) l10n.homeToday,
        for (final Holiday h in day.holidays)
          '${l10n.calendarHoliday} ${h.name}',
        if (mark != null) mark.label(context),
        for (final LeaveRequest r in day.leaves)
          r.status == LeaveStatus.pending
              ? '${context.leaveTypeName(r)} (${l10n.leaveStatusPending})'
              : context.leaveTypeName(r),
      ].join(', '),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Opacity(
          opacity: outside && !selected ? 0.4 : 1,
          child: SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: DayCircle(
                selected: selected,
                absence: leave == null
                    ? null
                    : absenceColor(context, leave.typeLabel, types),
                pending: leave?.status == LeaveStatus.pending,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Garde le numéro au centre du cercle.
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 20,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${day.date.day}',
                          style: context.textStyles.bodyLarge?.copyWith(
                            color:
                                onSelected ??
                                (today ? context.colors.primary : null),
                            fontWeight: today || selected
                                ? FontWeight.w800
                                : null,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: HoursMarkView.height,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (day.holidays.isNotEmpty)
                            HolidayMark(color: onSelected),
                          if (mark != null)
                            HoursMarkView(mark: mark, color: onSelected),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayDetails extends StatelessWidget {
  const _DayDetails({
    required this.day,
    required this.types,
    required this.complete,
    required this.onToday,
  });

  final CalendarDay day;
  final List<LeaveType> types;

  /// Tout est lu : un jour vide l'est vraiment.
  final bool complete;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool canDeclare = TimesheetDraft.canDeclareOn(day.date);
    void declare() => context.push(AppRoutes.declareHoursLocation(day.date));
    final List<Widget> cards = <Widget>[
      for (final Holiday h in day.holidays)
        DayCard(
          color: context.semanticColors.holiday,
          title: h.name,
          subtitle: l10n.calendarHoliday,
          value: h.halfDay ? l10n.holidayHalfDay : l10n.calendarAllDay,
        ),
      for (final TimesheetEntry e in day.entries)
        DayCard(
          color:
              CalendarDay.markOf(e)?.color(context) ??
              context.semanticColors.disabled,
          title: l10n.calendarWork,
          subtitle: <String>[
            context.formatHoursRange(
              e.start,
              e.end,
              endsNextDay: e.endsNextDay,
            ),
            if (e.categories.isNotEmpty) e.categories.names,
          ].join('\n'),
          value: context.formatDuration(e.durationMinutes),
          badge: TimesheetStatusBadge.entry(e),
          onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
        ),
      for (final LeaveRequest r in day.leaves)
        DayCard(
          color: absenceColor(context, r.typeLabel, types),
          title: context.leaveTypeName(r),
          subtitle: context.formatLeaveDates(r),
          value: context.formatDays(r.days),
          badge: LeaveStatusBadge(request: r),
          onTap: () => context.push(AppRoutes.leaveRequestLocation(r.id)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  context.formatWeekdayDayMonth(day.date),
                  style: context.textStyles.titleMedium,
                ),
              ),
            ),
            if (!DateUtils.isSameDay(day.date, DateTime.now()))
              IconButton(
                tooltip: l10n.calendarToday,
                icon: const Icon(Icons.today_outlined),
                onPressed: onToday,
              ),
            if (canDeclare && day.entries.isNotEmpty)
              IconButton.filledTonal(
                tooltip: l10n.calendarAddHours,
                icon: const Icon(Icons.add_rounded),
                onPressed: declare,
              ),
          ],
        ),
        AppSpacing.gapSm,
        for (final Widget c in cards)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: c,
          ),
        if (cards.isEmpty && complete) AppFootnote.hint(l10n.calendarNothing),
        if (canDeclare && day.entries.isEmpty) ...<Widget>[
          AppSpacing.gapMd,
          AppButton(
            label: l10n.homeDeclareHours,
            icon: Icons.more_time_rounded,
            onPressed: declare,
          ),
        ],
      ],
    );
  }
}

/// Le mois affiché dans le calendrier : par défaut, le mois en cours.
class _WeeksChart extends StatelessWidget {
  const _WeeksChart({required this.calendar});

  final MonthCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<MonthWeek> weeks = calendar.weekTotals;
    String days(MonthWeek w) => w.start.day == w.end.day
        ? '${w.start.day}'
        : '${w.start.day}–${w.end.day}';
    // Une semaine à venir n'est pas « 0 h ».
    String value(MonthWeek w) => w.minutes == 0
        ? (w.start.isAfter(today) ? '' : l10n.durationHours(0))
        : context.formatDuration(w.minutes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: l10n.calendarChartTitle),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.calendarChartTotal(
                  context.formatMonthYear(calendar.month),
                  calendar.totalMinutes == 0
                      ? l10n.durationHours(0)
                      : context.formatDuration(calendar.totalMinutes),
                ),
                style: context.textStyles.labelLarge,
              ),
              AppSpacing.gapLg,
              AppBarChart(
                values: <double>[
                  for (final MonthWeek w in weeks) w.minutes / 60,
                ],
                labels: <String>[for (final MonthWeek w in weeks) days(w)],
                valueLabels: <String>[
                  for (final MonthWeek w in weeks) value(w),
                ],
                maxBarWidth: 24,
              ),
              AppSpacing.gapSm,
              AppFootnote.hint(l10n.calendarChartNote),
            ],
          ),
        ),
      ],
    );
  }
}
