import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';

/// Écran 36 · Qui est responsable de quoi.
class RolesPage extends ConsumerWidget {
  const RolesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<RoleHolders>(
      value: ref.watch(rolesProvider),
      onRetry: () => ref.invalidate(rolesProvider),
      builder: (BuildContext _, RoleHolders holders) => AppTabPage(
        title: l10n.rolesTitle,
        onRefresh: () => ref.refresh(rolesProvider.future),
        children: <Widget>[
          for (final AssignableRole role in AssignableRole.values) ...<Widget>[
            AppSectionHeader(title: role.label(l10n)),
            AppFootnote.hint(role.hint(l10n)),
            AppSpacing.gapMd,
            AppListCard(
              children: <Widget>[
                if (holders[role]!.isEmpty)
                  AppListRow(title: l10n.rolesNobody)
                else
                  for (final RoleHolder h in holders[role]!)
                    AppListRow(
                      title: h.name,
                      leading: AppAvatar(
                        name: h.name,
                        size: AppDimensions.avatarSm,
                      ),
                      showChevron: true,
                      onTap: () => context.push(
                        AppRoutes.employeeRolesLocation(h.employeeId),
                      ),
                    ),
              ],
            ),
            AppSpacing.gapXl,
          ],
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.rolesChoosePerson,
            onPressed: () => context.push(AppRoutes.membersPath),
          ),
          AppSpacing.gapLg,
          AppFootnote(l10n.rolesNote),
        ],
      ),
    );
  }
}
