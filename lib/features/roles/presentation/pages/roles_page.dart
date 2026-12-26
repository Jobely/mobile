import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_shortcut_grid.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Écran 36 · Qui est responsable de quoi.
class RolesPage extends ConsumerWidget {
  const RolesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bool canManage = ref.can(AppPermissions.rolesManage);
    return AppAsyncView<List<RoleType>>(
      value: ref.watch(rolesProvider),
      onRetry: () => ref.invalidate(rolesProvider),
      builder: (BuildContext _, List<RoleType> types) => AppTabPage(
        title: l10n.rolesTitle,
        onRefresh: () => ref.refresh(rolesProvider.future),
        children: <Widget>[
          AppShortcutGrid(
            items: <AppShortcut>[
              AppShortcut(
                icon: Icons.person_add_alt_outlined,
                label: l10n.rolesChoosePerson,
                onTap: () => context.push(AppRoutes.membersPath),
              ),
              if (ref.can(AppPermissions.organizationManage))
                AppShortcut(
                  icon: Icons.groups_outlined,
                  label: l10n.groupsTitle,
                  onTap: () => context.push(AppRoutes.groupsPath),
                ),
              if (canManage)
                AppShortcut(
                  icon: Icons.add_moderator_outlined,
                  label: l10n.roleTypeAdd,
                  onTap: () => context.push(
                    AppRoutes.roleTypeLocation(AppRoutes.newRoleType),
                  ),
                ),
            ],
          ),
          AppSpacing.gapXl,
          for (final RoleType t in types) ...<Widget>[
            _TypeCard(type: t, canManage: canManage),
            AppSpacing.gapMd,
          ],
          AppSpacing.gapSm,
          AppFootnote(l10n.rolesNote),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.type, required this.canManage});

  final RoleType type;
  final bool canManage;

  static const int _maxShown = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int hidden = type.holders.length - _maxShown;
    void open() => context.push(AppRoutes.roleTypeLocation(type.id));
    return AppListCard(
      children: <Widget>[
        AppListRow(
          title: type.name,
          subtitle: type.hint(l10n),
          leading: AppIconBadge(icon: type.icon),
          trailing: type.active ? null : AppBadge(label: l10n.roleDisabled),
          showChevron: canManage,
          onTap: canManage ? open : null,
        ),
        if (type.holders.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppFootnote.hint(l10n.rolesNobody),
            ),
          ),
        for (final RoleHolder h in type.holders.take(_maxShown))
          HolderRow(holder: h),
        if (hidden > 0)
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.rolesMoreHolders(hidden),
            onPressed: canManage ? open : null,
          ),
      ],
    );
  }
}

/// Une personne et ce que sa responsabilité couvre.
class HolderRow extends StatelessWidget {
  const HolderRow({required this.holder, super.key});

  final RoleHolder holder;

  @override
  Widget build(BuildContext context) => AppListRow(
    title: holder.name,
    subtitle: holder.groups.isEmpty
        ? context.l10n.roleWholeCompany
        : holder.groups.joined,
    leading: AppAvatar(name: holder.name, size: AppDimensions.avatarSm),
    showChevron: true,
    onTap: () =>
        context.push(AppRoutes.employeeRolesLocation(holder.employeeId)),
  );
}
