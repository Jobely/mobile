import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Portraits des collaborateurs, à faire glisser : les absents du jour d'abord.
class TeamMembersCard extends ConsumerWidget {
  const TeamMembersCard({required this.absentIds, super.key});

  final Set<String> absentIds;

  static const int _maxShown = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // En cas d'échec, la carte ouvre encore la liste, qui dira pourquoi.
    final List<TeamMember>? members = ref.watch(membersProvider).value;
    final List<TeamMember> sorted = <TeamMember>[
      for (final TeamMember m in members ?? const <TeamMember>[])
        if (absentIds.contains(m.id)) m,
      for (final TeamMember m in members ?? const <TeamMember>[])
        if (!absentIds.contains(m.id)) m,
    ];
    final int hidden = sorted.length - _maxShown;
    final bool canInvite = ref.can(AppPermissions.employeesCreate);
    void openAll() => context.push(AppRoutes.membersPath);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          AppListRow(
            title: l10n.membersTitle,
            subtitle: members == null
                ? null
                : l10n.teamMembersCount(members.length),
            leading: const AppIconBadge(icon: Icons.groups_outlined),
            showChevron: true,
            onTap: openAll,
          ),
          if (sorted.isNotEmpty || canInvite)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (canInvite)
                    _Portrait(
                      label: l10n.teamInvite,
                      onTap: () => context.push(AppRoutes.inviteTeamPath),
                      child: const _RoundIcon(Icons.person_add_alt_1_outlined),
                    ),
                  for (final TeamMember m in sorted.take(_maxShown))
                    _Portrait(
                      label: m.name.trim().split(RegExp(r'\s+')).first,
                      semanticLabel: absentIds.contains(m.id)
                          ? l10n.teamMemberAbsent(m.name)
                          : m.name,
                      onTap: () =>
                          context.push(AppRoutes.employeeLocation(m.id)),
                      child: _Avatar(
                        name: m.name,
                        absent: absentIds.contains(m.id),
                      ),
                    ),
                  if (hidden > 0)
                    _Portrait(
                      label: '+$hidden',
                      semanticLabel: l10n.commonSeeAll,
                      onTap: openAll,
                      child: const _RoundIcon(Icons.more_horiz_rounded),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const double _portraitSize = 52;

class _Portrait extends StatelessWidget {
  const _Portrait({
    required this.label,
    required this.onTap,
    required this.child,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel ?? label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: SizedBox(
          width: MediaQuery.textScalerOf(context).scale(56),
          child: Column(
            children: <Widget>[
              child,
              AppSpacing.gapXs,
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelMedium?.copyWith(
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: _portraitSize / 2,
    backgroundColor: context.colors.primaryContainer,
    child: Icon(icon, color: context.colors.onPrimaryContainer),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.absent});

  final String name;
  final bool absent;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = AppTone.warning.colors(context);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        AppAvatar(name: name, size: _portraitSize),
        if (absent)
          Positioned(
            right: -4,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.surface, width: 2),
              ),
              child: Icon(Icons.event_busy_rounded, size: 14, color: fg),
            ),
          ),
      ],
    );
  }
}
