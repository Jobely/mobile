import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_card_carousel.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/features/home/domain/month_calendar.dart';
import 'package:jobely/features/home/presentation/widgets/calendar_marks.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

/// Pied de page de l'accueil : ce que veut dire chaque couleur et chaque signe.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({
    required this.showAbsences,
    required this.types,
    super.key,
  });

  final bool showAbsences;
  final List<LeaveType> types;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int colored = context.semanticColors.absences.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: l10n.calendarLegendTitle),
        AppCardCarousel(
          children: <Widget>[
            _Category(
              icon: Icons.schedule_outlined,
              title: l10n.calendarLegendHours,
              items: <(Widget, String)>[
                for (final HoursMark m in const <HoursMark>[
                  HoursMark.filled,
                  HoursMark.confirmed,
                  HoursMark.disputed,
                  HoursMark.correction,
                ])
                  (HoursMarkView(mark: m), m.label(context)),
              ],
            ),
            if (showAbsences)
              _Category(
                icon: Icons.beach_access_outlined,
                title: l10n.calendarLegendAbsences,
                items: <(Widget, String)>[
                  for (final LeaveType t in types.take(colored))
                    (
                      DayCircle(absence: absenceColor(context, t.label, types)),
                      t.label,
                    ),
                  (
                    DayCircle(absence: context.semanticColors.disabled),
                    types.isEmpty
                        ? l10n.leaveTypeHidden
                        : l10n.calendarLegendOther,
                  ),
                  (
                    DayCircle(
                      absence: context.colors.onSurfaceVariant,
                      pending: true,
                    ),
                    l10n.calendarLegendPending,
                  ),
                ],
              ),
            _Category(
              icon: Icons.calendar_month_outlined,
              title: l10n.calendarLegendDays,
              items: <(Widget, String)>[
                (const DayCircle(selected: true), l10n.calendarLegendSelected),
                (
                  Text(
                    '${DateTime.now().day}',
                    style: context.textStyles.titleMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  l10n.homeToday,
                ),
                if (showAbsences) (const HolidayMark(), l10n.calendarHoliday),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Une catégorie de signes, sur sa carte.
class _Category extends StatelessWidget {
  const _Category({
    required this.icon,
    required this.title,
    required this.items,
  });

  final IconData icon;

  final String title;
  final List<(Widget, String)> items;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            AppIconBadge(icon: icon),
            AppSpacing.gapMd,
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, style: context.textStyles.titleMedium),
              ),
            ),
          ],
        ),
        AppSpacing.gapXs,
        for (final (Widget sign, String label) in items)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 24,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox.square(
                        dimension: 24,
                        child: Center(child: sign),
                      ),
                    ),
                  ),
                ),
                AppSpacing.gapMd,
                Expanded(
                  child: Text(label, style: context.textStyles.bodyMedium),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
