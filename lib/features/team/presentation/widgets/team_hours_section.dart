import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/features/team/presentation/widgets/member_hours_card.dart';

/// Heures déclarées, une carte dépliable par personne : une seule ouverte.
class TeamHoursSection extends ConsumerStatefulWidget {
  const TeamHoursSection({
    required this.showWaiting,
    required this.onShowWaiting,
    super.key,
  });

  /// Heures renvoyées, en attente d'une réponse, plutôt que celles à contrôler.
  final bool showWaiting;
  final ValueChanged<bool> onShowWaiting;

  @override
  ConsumerState<TeamHoursSection> createState() => _TeamHoursSectionState();
}

class _TeamHoursSectionState extends ConsumerState<TeamHoursSection>
    with AutomaticKeepAliveClientMixin {
  static const int _maxShown = 5;

  String? _openId;
  bool _allClosed = false;
  bool _showAll = false;

  /// La section garde sa carte ouverte quand elle sort de l'écran.
  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(TeamHoursSection old) {
    super.didUpdateWidget(old);
    if (old.showWaiting == widget.showWaiting) return;
    _openId = null;
    _allClosed = false;
    _showAll = false;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AppAsyncView<TeamOverview>(
      value: ref.watch(teamOverviewProvider),
      onRetry: () => ref.invalidate(teamOverviewProvider),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, TeamOverview data) {
    final l10n = context.l10n;
    final bool waiting = widget.showWaiting && data.waiting.isNotEmpty;
    final List<List<TeamTimesheet>> people = TeamOverview.byMember(
      waiting ? data.waiting : data.pending,
    );
    // Une fois la carte ouverte traitée, la suivante s'ouvre.
    final String? openId = _allClosed || people.isEmpty
        ? null
        : people.any((List<TeamTimesheet> p) => p.first.memberId == _openId)
        ? _openId
        : people.first.first.memberId;
    final int hidden = _showAll ? 0 : people.length - _maxShown;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: waiting
              ? l10n.teamWaiting
              : l10n.teamPendingCount(data.pendingCount),
        ),
        if (data.waiting.isNotEmpty) ...<Widget>[
          AppSegmentedControl<bool>(
            segments: <AppSegment<bool>>[
              AppSegment<bool>(
                value: false,
                label: '${l10n.teamToReview} (${data.pendingCount})',
              ),
              AppSegment<bool>(
                value: true,
                label: '${l10n.teamAwaiting} (${data.waiting.length})',
              ),
            ],
            selected: waiting,
            onChanged: widget.onShowWaiting,
          ),
          AppSpacing.gapMd,
        ],
        if (people.isEmpty) const _AllClear(),
        for (final (int i, List<TeamTimesheet> items)
            in people.take(people.length - (hidden > 0 ? hidden : 0)).indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md),
            child: MemberHoursCard(
              key: ValueKey<String>(items.first.memberId),
              items: items,
              open: items.first.memberId == openId,
              onToggle: () => setState(() {
                _allClosed = items.first.memberId == openId;
                _openId = items.first.memberId;
              }),
            ),
          ),
        if (hidden > 0) ...<Widget>[
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            icon: Icons.expand_more_rounded,
            label: l10n.teamShowMore(hidden),
            onPressed: () => setState(() => _showAll = true),
          ),
        ],
      ],
    );
  }
}

class _AllClear extends StatelessWidget {
  const _AllClear();

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = AppTone.success.colors(context);
    return AppCard(
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 24,
            backgroundColor: bg,
            child: Icon(Icons.task_alt_rounded, color: fg),
          ),
          AppSpacing.gapLg,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.teamEmptyTitle,
                  style: context.textStyles.titleMedium,
                ),
                AppSpacing.gapXs,
                Text(
                  context.l10n.teamEmptyMessage,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
