import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Réglages (onglet des profils administrateur et finance) : point d'entrée
/// vers abonnement, journal d'audit et informations légales.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSession? session = ref.watch(sessionProvider);
    final bool canBilling =
        session?.can(AppPermissions.subscriptionsManage) ?? false;
    final bool canAudit = session?.can(AppPermissions.auditView) ?? false;

    return AppTabPage(
      title: l10n.navSettings,
      children: <Widget>[
        AppListCard(
          children: <Widget>[
            if (canBilling)
              AppListRow(
                title: l10n.subAdminTitle,
                leading: const AppIconBadge(icon: Icons.credit_card_outlined),
                showChevron: true,
                onTap: () => context.push(AppRoutes.subscriptionAdminPath),
              ),
            if (session?.isOwner ?? false)
              AppListRow(
                title: l10n.securityTitle,
                leading: const AppIconBadge(icon: Icons.lock_outline_rounded),
                showChevron: true,
                onTap: () => context.push(AppRoutes.companySecurityPath),
              ),
            if (canAudit)
              AppListRow(
                title: l10n.auditTitle,
                leading: const AppIconBadge(icon: Icons.fact_check_outlined),
                showChevron: true,
                onTap: () => context.push(AppRoutes.auditPath),
              ),
            if (session?.can(AppPermissions.dataRequestsManage) ?? false)
              AppListRow(
                title: l10n.dataTeamTitle,
                leading: const AppIconBadge(icon: Icons.edit_note_rounded),
                showChevron: true,
                onTap: () => context.push(AppRoutes.dataRequestsPath),
              ),
            if (session?.can(AppPermissions.projectsManage) ?? false)
              AppListRow(
                title: l10n.workCategoriesTitle,
                leading: const AppIconBadge(icon: Icons.category_outlined),
                showChevron: true,
                onTap: () => context.push(AppRoutes.workCategoriesPath),
              ),
            if (session?.can(AppPermissions.leaveManageTypes) ?? false)
              AppListRow(
                title: l10n.leaveSettingsTitle,
                leading: const AppIconBadge(icon: Icons.beach_access_outlined),
                showChevron: true,
                onTap: () => context.push(AppRoutes.leaveSettingsPath),
              ),
            AppListRow(
              title: l10n.notificationsTitle,
              leading: const AppIconBadge(
                icon: Icons.notifications_none_rounded,
              ),
              showChevron: true,
              onTap: () => context.push(AppRoutes.notificationSettingsPath),
            ),
            AppListRow(
              title: l10n.termsTitle,
              leading: const AppIconBadge(icon: Icons.description_outlined),
              showChevron: true,
              onTap: () => context.push(AppRoutes.termsPath),
            ),
            AppListRow(
              title: l10n.privacyTitle,
              leading: const AppIconBadge(icon: Icons.shield_outlined),
              showChevron: true,
              onTap: () => context.push(AppRoutes.privacyPath),
            ),
            AppListRow(
              title: l10n.contactTitle,
              leading: const AppIconBadge(icon: Icons.mail_outline_rounded),
              showChevron: true,
              onTap: () => context.push(AppRoutes.contactSalesPath),
            ),
            AppListRow(
              title: l10n.navProfile,
              leading: const AppIconBadge(icon: Icons.person_outline_rounded),
              showChevron: true,
              onTap: () => context.push(AppRoutes.profilePath),
            ),
          ],
        ),
        AppSpacing.gapXl,
        const SignOutButton(),
      ],
    );
  }
}
