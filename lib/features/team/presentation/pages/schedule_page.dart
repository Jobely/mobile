import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 33 · Planning de l'équipe (semaine, couverture signalée par le serveur).
class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  static const double _nameWidth = 96;
  static const double _cellWidth = 64;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<TeamSchedule> schedule = ref.watch(teamScheduleProvider);
    final String locale = Localizations.localeOf(context).toString();

    return AppAsyncView<TeamSchedule>(
      value: schedule,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(teamScheduleProvider),
      builder: (BuildContext _, TeamSchedule data) {
        final int days = data.rows.isEmpty ? 5 : data.rows.first.cells.length;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.teamPath),
          title: l10n.scheduleTitle,
          subtitle:
              '${data.teamName} · ${context.formatDateRange(data.weekStart, data.weekEnd)}',
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const SizedBox(width: _nameWidth),
                      for (int i = 0; i < days; i++)
                        SizedBox(
                          width: _cellWidth,
                          child: Center(
                            child: Text(
                              DateFormat.E(
                                locale,
                              ).format(data.weekStart.add(Duration(days: i))),
                              style: context.textStyles.labelMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  for (final ScheduleRow row in data.rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: _nameWidth,
                            child: Text(
                              row.name,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          for (final ScheduleCell c in row.cells)
                            SizedBox(
                              width: _cellWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: _Cell(cell: c),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            for (final String alert in data.alerts) ...<Widget>[
              AppSpacing.gapMd,
              AppBanner(tone: AppTone.warning, message: alert),
            ],
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.cell});

  final ScheduleCell cell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, AppTone tone) = switch (cell.kind) {
      ShiftKind.work => ('${cell.startHour}–${cell.endHour}', AppTone.info),
      ShiftKind.leave => (l10n.scheduleLeave, AppTone.warning),
      ShiftKind.off => ('—', AppTone.neutral),
    };
    final (Color bg, Color fg) = tone.colors(context);
    return Container(
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.smAll),
      child: Text(
        label,
        style: context.textStyles.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}
