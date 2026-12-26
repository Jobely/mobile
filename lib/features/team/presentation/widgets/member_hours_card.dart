import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/send_back_sheet.dart';
import 'package:jobely/features/attendance/presentation/widgets/timesheet_status_badge.dart';
import 'package:jobely/features/team/domain/team_models.dart';

/// Déclarations d'une personne : le total, puis le détail une fois dépliée.
class MemberHoursCard extends StatelessWidget {
  const MemberHoursCard({
    required this.items,
    required this.open,
    required this.onToggle,
    super.key,
  });

  /// D'une seule personne, jamais vide.
  final List<TeamTimesheet> items;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final String name = items.first.memberName;
    final int minutes = items.fold(
      0,
      (int sum, TeamTimesheet t) => sum + t.entry.durationMinutes,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Row(
                  children: <Widget>[
                    ExcludeSemantics(child: AppAvatar(name: name)),
                    AppSpacing.gapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(name, style: context.textStyles.titleMedium),
                          Text(
                            '${context.l10n.teamDeclarationsCount(items.length)}'
                            ' · ${_duration(context, minutes)}',
                            style: context.textStyles.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: AppDurations.medium,
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: AppDurations.medium,
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      children: <Widget>[
                        for (final (int i, TeamTimesheet t) in items.indexed)
                          Padding(
                            padding: EdgeInsets.only(
                              top: i == 0 ? 0 : AppSpacing.sm,
                            ),
                            child: _Declaration(t),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Insécable : « 7 h 30 » ne se coupe pas en fin de ligne.
String _duration(BuildContext context, int minutes) =>
    context.formatDuration(minutes).replaceAll(' ', '\u00A0');

class _Declaration extends ConsumerWidget {
  const _Declaration(this.item);

  final TeamTimesheet item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final TimesheetEntry e = item.entry;
    final bool busy = ref.watch(hoursControllerProvider).isLoading;

    Future<void> run(Future<bool> Function(HoursController) action) async {
      final bool ok = await action(ref.read(hoursControllerProvider.notifier));
      if (ok || !context.mounted) return;
      final Object? error = ref.read(hoursControllerProvider).error;
      if (error != null) AppFeedback.showError(context, error);
    }

    Future<void> sendBack() async {
      final ({SendBackKind kind, String reason})? r = await showSendBackSheet(
        context,
      );
      if (r == null) return;
      await run((HoursController c) => c.sendBack(e, r.kind, r.reason));
    }

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: AppRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.hoursEntryLocation(e.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _DateLeaf(e.date),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            children: <Widget>[
                              Text(
                                _duration(context, e.durationMinutes),
                                style: context.textStyles.titleLarge,
                              ),
                              TimesheetStatusBadge.entry(e),
                            ],
                          ),
                        ),
                        AppSpacing.gapSm,
                        _DayBar(e),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  _Fact(
                    Icons.schedule_rounded,
                    context.formatHoursRange(
                      e.start,
                      e.end,
                      endsNextDay: e.endsNextDay,
                    ),
                  ),
                  if (e.breakMinutes > 0)
                    _Fact(
                      Icons.free_breakfast_outlined,
                      l10n.teamBreak(_duration(context, e.breakMinutes)),
                    ),
                  for (final WorkCategory c in e.categories)
                    _Fact(Icons.work_outline_rounded, c.name),
                ],
              ),
              if (item.lastComment != null) ...<Widget>[
                AppSpacing.gapMd,
                AppBanner(message: l10n.hoursQuote(item.lastComment!)),
              ],
              if (!e.canConfirm && e.canContest) ...<Widget>[
                AppSpacing.gapSm,
                Text(l10n.teamNeedsOther, style: context.textStyles.bodySmall),
              ],
              if (e.canConfirm ||
                  (e.canSendBack && !e.needsAnswer)) ...<Widget>[
                AppSpacing.gapMd,
                _Actions(
                  onSendBack: busy ? null : sendBack,
                  onConfirm: busy
                      ? null
                      : () => run((HoursController c) => c.confirm(e)),
                  canSendBack: e.canSendBack,
                  canConfirm: e.canConfirm,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Renvoyer et confirmer côte à côte ; sans icône si la place manque, puis
/// l'un sous l'autre si le texte est agrandi.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.onSendBack,
    required this.onConfirm,
    required this.canSendBack,
    required this.canConfirm,
  });

  final VoidCallback? onSendBack;
  final VoidCallback? onConfirm;
  final bool canSendBack;
  final bool canConfirm;

  /// Place du plus long libellé, puis avec son icône ; marges à part.
  static const double _label = 88;
  static const double _labelAndIcon = _label + AppDimensions.iconSm;
  static const double _margins = AppSpacing.md * 2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      final bool both = canSendBack && canConfirm;
      final double half = (box.maxWidth - AppSpacing.md) / 2;
      final bool stacked = both && half < scaler.scale(_label) + _margins;
      final bool icons =
          !both ||
          stacked ||
          half >= scaler.scale(_labelAndIcon) + AppSpacing.sm + _margins;
      final List<Widget> buttons = <Widget>[
        if (canSendBack)
          AppButton(
            compact: true,
            variant: AppButtonVariant.secondary,
            icon: icons ? Icons.reply_rounded : null,
            label: context.l10n.sendBackAction,
            onPressed: onSendBack,
          ),
        if (canConfirm)
          AppButton(
            compact: true,
            icon: icons ? Icons.check_rounded : null,
            label: context.l10n.teamConfirm,
            onPressed: onConfirm,
          ),
      ];
      if (!both) return buttons.single;
      return stacked
          ? Column(
              children: <Widget>[buttons.last, AppSpacing.gapSm, buttons.first],
            )
          : Row(
              children: <Widget>[
                Expanded(child: buttons.first),
                AppSpacing.gapMd,
                Expanded(child: buttons.last),
              ],
            );
    },
  );
}

/// Feuille de calendrier : jour de la semaine, quantième, mois.
class _DateLeaf extends StatelessWidget {
  const _DateLeaf(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final TextStyle? small = context.textStyles.labelSmall?.copyWith(
      color: context.colors.onPrimaryContainer,
    );
    final String locale = Localizations.localeOf(context).toString();
    return Semantics(
      label: context.formatWeekdayDayMonth(date),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.minTouchTarget,
        ),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: AppRadius.mdAll,
        ),
        child: Column(
          children: <Widget>[
            Text(context.formatWeekdayShort(date.weekday), style: small),
            Text(
              '${date.day}',
              style: context.textStyles.titleLarge?.copyWith(
                color: context.colors.onPrimaryContainer,
              ),
            ),
            Text(DateFormat.MMM(locale).format(date), style: small),
          ],
        ),
      ),
    );
  }
}

/// Place des heures dans la journée, de minuit à minuit ; après minuit, la
/// barre reprend au début. Les heures sont aussi écrites en dessous.
class _DayBar extends StatelessWidget {
  const _DayBar(this.entry);

  final TimesheetEntry entry;

  static const int _day = 24 * 60;

  @override
  Widget build(BuildContext context) {
    final int start = entry.start.minutesOfDay;
    final int end = entry.end.minutesOfDay;
    final List<(int, bool)> parts = entry.endsNextDay
        ? <(int, bool)>[(end, true), (start - end, false), (_day - start, true)]
        : <(int, bool)>[
            (start, false),
            (end - start, true),
            (_day - end, false),
          ];
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.pillAll,
        child: SizedBox(
          height: 8,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (int minutes, bool worked) in parts)
                if (minutes > 0)
                  Expanded(
                    flex: minutes,
                    child: ColoredBox(
                      color: worked && !entry.cancelled
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(icon, size: 16, color: context.colors.onSurfaceVariant),
      AppSpacing.gapXs,
      Flexible(
        child: Text(
          label,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}
