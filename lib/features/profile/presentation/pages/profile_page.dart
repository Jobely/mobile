import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/presentation/providers/profile_providers.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Écran 29 · Profil et sécurité.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(SecuritySettingsController c) action,
  ) async {
    final bool ok = await action(
      ref.read(securitySettingsControllerProvider.notifier),
    );
    if (!ok && context.mounted) {
      AppFeedback.showError(
        context,
        ref.read(securitySettingsControllerProvider).error!,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSession? session = ref.watch(sessionProvider);
    final AsyncValue<ProfileOverview> profile = ref.watch(profileProvider);
    final bool busy = ref.watch(securitySettingsControllerProvider).isLoading;

    return AppAsyncView<ProfileOverview>(
      value: profile,
      onRetry: () => ref.invalidate(profileProvider),
      builder: (BuildContext _, ProfileOverview data) => AppTabPage(
        title: l10n.profileTitle,
        onRefresh: () => ref.refresh(profileProvider.future),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                AppAvatar(name: data.displayName, size: AppDimensions.avatarLg),
                AppSpacing.gapLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        data.displayName,
                        style: context.textStyles.titleMedium,
                      ),
                      Text(
                        <String>[
                          if (data.roleLabel.isNotEmpty) data.roleLabel,
                          if (data.teamName != null) data.teamName!,
                        ].join(' · '),
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.profileSecurity),
          AppListCard(
            children: <Widget>[
              if (data.twoFactorEnabled case final bool enabled)
                AppToggleRow(
                  label: l10n.profileTwoFactor,
                  value: enabled,
                  onChanged: busy
                      ? null
                      : (bool v) => _run(
                          context,
                          ref,
                          (SecuritySettingsController c) => c.setTwoFactor(v),
                        ),
                ),
              if (data.biometricEnabled case final bool enabled)
                AppToggleRow(
                  label: l10n.profileBiometric,
                  value: enabled,
                  onChanged: busy
                      ? null
                      : (bool v) => _run(
                          context,
                          ref,
                          (SecuritySettingsController c) => c.setBiometric(v),
                        ),
                ),
              if (data.connectedDevices case final int devices)
                AppListRow(
                  title: l10n.profileDevices,
                  trailing: Text('$devices'),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.profilePendingPath),
                ),
              AppListRow(
                title: l10n.notificationsTitle,
                showChevron: true,
                onTap: () => context.push(AppRoutes.notificationSettingsPath),
              ),
              if (session != null)
                AppListRow(
                  title: l10n.profileEmail,
                  subtitle: session.email,
                  trailing: session.emailVerified
                      ? null
                      : Text(l10n.profileEmailToConfirm),
                  showChevron: true,
                  onTap: () => context.push(
                    session.emailVerified
                        ? AppRoutes.changeEmailPath
                        : AppRoutes.verifyEmailPath,
                  ),
                ),
              AppListRow(
                title: l10n.profileChangePassword,
                showChevron: true,
                onTap: () => context.push(AppRoutes.changePasswordPath),
              ),
            ],
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.profileMyData),
          AppListCard(
            children: <Widget>[
              AppListRow(
                title: l10n.profileExportData,
                showChevron: true,
                onTap: busy
                    ? null
                    : () async {
                        await _run(
                          context,
                          ref,
                          (SecuritySettingsController c) => c.exportData(),
                        );
                        if (context.mounted &&
                            !ref
                                .read(securitySettingsControllerProvider)
                                .hasError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.profileExportRequested),
                            ),
                          );
                        }
                      },
              ),
              AppListRow(
                title: l10n.profileRectification,
                showChevron: true,
                onTap: () => context.push(AppRoutes.profilePendingPath),
              ),
              AppListRow(
                title: l10n.privacyTitle,
                showChevron: true,
                onTap: () => context.push(AppRoutes.privacyPath),
              ),
            ],
          ),
          AppSpacing.gapXl,
          const SignOutButton(),
        ],
      ),
    );
  }
}
