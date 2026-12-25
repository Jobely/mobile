import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Collaborateurs que l'utilisateur a le droit de voir.
class MembersPage extends ConsumerWidget {
  const MembersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<List<TeamMember>>(
        value: ref.watch(membersProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (BuildContext _, List<TeamMember> members) => AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.teamPath),
          title: context.l10n.membersTitle,
          children: <Widget>[
            _MemberList(
              members: members,
              onTap: (TeamMember m) =>
                  context.push(AppRoutes.employeeLocation(m.id)),
            ),
            if (ref.can(AppPermissions.employeesArchive)) ...<Widget>[
              AppSpacing.gapLg,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: context.l10n.formerMembersTitle,
                onPressed: () => context.push(AppRoutes.formerMembersPath),
              ),
            ],
          ],
        ),
      );
}

/// Collaborateurs partis : fiches conservées, à consulter ou réintégrer.
class FormerMembersPage extends ConsumerWidget {
  const FormerMembersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<List<TeamMember>>(
        value: ref.watch(formerMembersProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(formerMembersProvider),
        builder: (BuildContext _, List<TeamMember> members) => AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.membersPath),
          title: context.l10n.formerMembersTitle,
          children: <Widget>[
            if (members.isEmpty)
              AppBanner(message: context.l10n.formerMembersEmpty)
            else
              _MemberList(
                members: members,
                onTap: (TeamMember m) =>
                    context.push(AppRoutes.employeeLocation(m.id)),
              ),
          ],
        ),
      );
}

/// Choix du responsable direct d'un collaborateur.
class ManagerPickerPage extends ConsumerWidget {
  const ManagerPickerPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(setManagerControllerProvider);
    final EmployeeFile? file = ref
        .watch(employeeFileProvider(employeeId))
        .value;

    Future<void> choose(String? managerId) async {
      if (state.isLoading) return;
      final bool ok = await ref
          .read(setManagerControllerProvider.notifier)
          .choose(employeeId, managerId);
      if (ok && context.mounted) {
        context.popOrGo(AppRoutes.employeeLocation(employeeId));
      }
    }

    return AppAsyncView<List<TeamMember>>(
      value: ref.watch(membersProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(membersProvider),
      builder: (BuildContext _, List<TeamMember> members) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.employeeLocation(employeeId)),
        title: l10n.managerTitle,
        subtitle: file?.name,
        children: <Widget>[
          AppBanner(message: l10n.managerHint),
          if (state.hasError && !state.isLoading) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(state.error!, l10n),
            ),
          ],
          AppSpacing.gapLg,
          if (file?.managerId != null) ...<Widget>[
            AppListCard(
              children: <Widget>[
                AppListRow(
                  title: l10n.managerNone,
                  leading: const AppIconBadge(icon: Icons.person_off_outlined),
                  onTap: () => choose(null),
                ),
              ],
            ),
            AppSpacing.gapLg,
          ],
          _MemberList(
            // Sans compte, impossible de contrôler des heures.
            members: <TeamMember>[
              for (final TeamMember m in members)
                if (m.hasAccount && m.id != employeeId) m,
            ],
            selectedId: file?.managerId,
            onTap: (TeamMember m) => choose(m.id),
          ),
        ],
      ),
    );
  }
}

/// Liste filtrée par nom ou fonction.
class _MemberList extends StatefulWidget {
  const _MemberList({
    required this.members,
    required this.onTap,
    this.selectedId,
  });

  final List<TeamMember> members;
  final ValueChanged<TeamMember> onTap;
  final String? selectedId;

  @override
  State<_MemberList> createState() => _MemberListState();
}

class _MemberListState extends State<_MemberList> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List<TeamMember> shown = <TeamMember>[
      for (final TeamMember m in widget.members)
        if ('${m.name} ${m.jobTitle ?? ''}'.toLowerCase().contains(_search)) m,
    ];
    return Column(
      children: <Widget>[
        AppTextField(
          label: l10n.membersSearch,
          prefixIcon: Icons.search_rounded,
          onChanged: (String v) =>
              setState(() => _search = v.trim().toLowerCase()),
        ),
        AppSpacing.gapLg,
        if (shown.isEmpty)
          AppEmptyState(title: l10n.membersEmpty)
        else
          AppListCard(
            children: <Widget>[
              for (final TeamMember m in shown)
                AppListRow(
                  title: m.name,
                  subtitle: m.jobTitle,
                  leading: AppAvatar(
                    name: m.name,
                    size: AppDimensions.avatarSm,
                  ),
                  trailing: m.id == widget.selectedId
                      ? Icon(Icons.check_rounded, color: context.colors.primary)
                      : null,
                  showChevron: widget.selectedId == null,
                  onTap: () => widget.onTap(m),
                ),
            ],
          ),
      ],
    );
  }
}
