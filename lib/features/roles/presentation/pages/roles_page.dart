import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/widgets/permission_labels.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Écran 36 · Rôles et permissions (granulaires, journalisées côté serveur).
class RolesPage extends ConsumerWidget {
  const RolesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<List<RoleSummary>> roles = ref.watch(rolesProvider);
    final String? chosen = ref.watch(selectedRoleProvider);

    return AppAsyncView<List<RoleSummary>>(
      value: roles,
      onRetry: () => ref.invalidate(rolesProvider),
      builder: (BuildContext _, List<RoleSummary> data) {
        final String? roleId = chosen ?? (data.isEmpty ? null : data.first.id);
        return AppTabPage(
          title: l10n.rolesTitle,
          children: <Widget>[
            AppDropdown<String>(
              label: l10n.rolesRole,
              value: roleId,
              items: <AppDropdownItem<String>>[
                for (final RoleSummary r in data)
                  AppDropdownItem<String>(
                    value: r.id,
                    label: '${r.label} · ${l10n.rolesMembers(r.memberCount)}',
                  ),
              ],
              onChanged: (String? id) {
                if (id != null)
                  ref.read(selectedRoleProvider.notifier).select(id);
              },
            ),
            AppSpacing.gapLg,
            if (roleId == null)
              const AppLoader()
            else
              _RoleDetailsView(roleId: roleId),
          ],
        );
      },
    );
  }
}

class _RoleDetailsView extends ConsumerWidget {
  const _RoleDetailsView({required this.roleId});

  final String roleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<RoleDetails> details = ref.watch(
      roleDetailsProvider(roleId),
    );
    final AppSession? session = ref.watch(sessionProvider);
    final bool canEdit = session?.can(AppPermissions.rolesManage) ?? false;
    final bool busy = ref.watch(permissionToggleControllerProvider).isLoading;

    return details.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox(height: 120, child: AppLoader()),
      error: (Object e, StackTrace _) => SizedBox(
        height: 320,
        child: AppFailureView(
          error: e,
          onRetry: () => ref.invalidate(roleDetailsProvider(roleId)),
        ),
      ),
      data: (RoleDetails d) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppListCard(
            children: <Widget>[
              AppListRow(title: l10n.rolesScope, trailing: Text(d.scopeLabel)),
            ],
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.rolesPermissions),
          AppListCard(
            children: <Widget>[
              for (final RolePermission p in d.permissions)
                AppToggleRow(
                  label: permissionLabel(l10n, p.key),
                  value: p.granted,
                  onChanged: (!canEdit || busy)
                      ? null
                      : (bool v) async {
                          final bool ok = await ref
                              .read(permissionToggleControllerProvider.notifier)
                              .set(roleId: roleId, key: p.key, granted: v);
                          if (!ok && context.mounted) {
                            AppFeedback.showError(
                              context,
                              ref
                                  .read(permissionToggleControllerProvider)
                                  .error!,
                            );
                          }
                        },
                ),
            ],
          ),
          if (d.permissions.any(
            (RolePermission p) => isSensitivePermission(p.key),
          )) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(
              tone: AppTone.warning,
              message: l10n.rolesSensitiveNotice,
            ),
          ],
          AppSpacing.gapLg,
          AppFootnote(l10n.rolesNote),
        ],
      ),
    );
  }
}
