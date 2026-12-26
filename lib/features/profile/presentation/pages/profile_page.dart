import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/protected_document.dart';
import 'package:jobely/features/personal_data/presentation/widgets/export_my_data.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/presentation/providers/profile_providers.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Écran 29 · Profil et sécurité.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  /// Droits qui ouvrent les salaires, la paie ou l'abonnement.
  static bool _isAdvised(AppSession s) => <String>[
    AppPermissions.compensationConfigure,
    AppPermissions.payrollValidate,
    AppPermissions.subscriptionsManage,
  ].any(s.can);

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
    final bool exporting = ref.watch(documentControllerProvider).isLoading;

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
              if (session != null)
                AppListRow(
                  title: l10n.profileTwoFactor,
                  subtitle: !session.mfa.enabled && _isAdvised(session)
                      ? l10n.mfaAdvised
                      : null,
                  trailing: AppBadge(
                    label: session.mfa.enabled ? l10n.mfaOn : l10n.mfaOff,
                    tone: session.mfa.enabled
                        ? AppTone.success
                        : AppTone.neutral,
                  ),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.mfaPath),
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
              AppListRow(
                title: l10n.profileDevices,
                showChevron: true,
                onTap: () => context.push(AppRoutes.devicesPath),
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
                subtitle: l10n.profileExportHint,
                trailing: exporting
                    ? const SizedBox.square(
                        dimension: AppDimensions.iconSm,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                showChevron: true,
                onTap: exporting ? null : () => exportMyData(context, ref),
              ),
              AppListRow(
                title: l10n.profileRectification,
                subtitle: l10n.profileRectificationHint,
                showChevron: true,
                onTap: () => context.push(AppRoutes.ownDataRequestsPath),
              ),
              AppListRow(
                title: l10n.termsTitle,
                showChevron: true,
                onTap: () => context.push(AppRoutes.termsPath),
              ),
              AppListRow(
                title: l10n.privacyTitle,
                showChevron: true,
                onTap: () => context.push(AppRoutes.privacyPath),
              ),
              AppListRow(
                title: l10n.deletionTitle,
                subtitle: session?.deletion?.mine ?? false
                    ? l10n.deletionPlannedTitle
                    : null,
                showChevron: true,
                onTap: () => context.push(AppRoutes.deleteAccountPath),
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
