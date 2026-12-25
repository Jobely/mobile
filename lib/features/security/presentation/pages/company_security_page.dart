import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_selectable_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';

/// Double authentification dans l'entreprise (propriétaire seulement).
class CompanySecurityPage extends ConsumerWidget {
  const CompanySecurityPage({super.key});

  Future<bool> _run(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(SecurityController c) action,
  ) async {
    final bool ok = await runWithPassword(
      context,
      action: () => action(ref.read(securityControllerProvider.notifier)),
      failure: () => ref.read(securityControllerProvider).error,
    );
    if (!context.mounted) return ok;
    if (ok) {
      ref.invalidate(companySecurityProvider);
    } else {
      AppFeedback.showError(
        context,
        ref.read(securityControllerProvider).error!,
      );
    }
    return ok;
  }

  Future<void> _reset(
    BuildContext context,
    WidgetRef ref,
    MemberSecurity member,
  ) async {
    final l10n = context.l10n;
    final bool sure = await AppDialog.confirm(
      context,
      title: l10n.securityResetTitle(member.name),
      message: l10n.securityResetMessage,
      confirmLabel: l10n.securityReset,
      isDestructive: true,
    );
    if (!sure || !context.mounted) return;
    final bool ok = await _run(
      context,
      ref,
      (SecurityController c) => c.resetMember(member.id),
    );
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.securityResetDone(member.name))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bool busy = ref.watch(securityControllerProvider).isLoading;
    return AppAsyncView<CompanySecurity>(
      value: ref.watch(companySecurityProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(companySecurityProvider),
      builder: (BuildContext _, CompanySecurity data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.settingsPath),
        title: l10n.securityTitle,
        subtitle: l10n.securitySubtitle,
        children: <Widget>[
          AppSectionHeader(title: l10n.profileTwoFactor),
          for (final MfaPolicy p in MfaPolicy.values) ...<Widget>[
            AppSelectableCard(
              showRadio: true,
              selected: p == data.policy,
              onTap: () {
                if (busy || p == data.policy) return;
                _run(context, ref, (SecurityController c) => c.setPolicy(p));
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    switch (p) {
                      MfaPolicy.off => l10n.securityOff,
                      MfaPolicy.sensitive => l10n.securitySensitive,
                      MfaPolicy.all => l10n.securityAll,
                    },
                    style: context.textStyles.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    switch (p) {
                      MfaPolicy.off => l10n.securityOffHint,
                      MfaPolicy.sensitive => l10n.securitySensitiveHint,
                      MfaPolicy.all => l10n.securityAllHint,
                    },
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapSm,
          ],
          AppFootnote.hint(l10n.securityDelay),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.securityMembers),
          AppListCard(
            children: <Widget>[
              for (final MemberSecurity m in data.members)
                AppListRow(
                  title: m.name,
                  subtitle: !m.enabled && m.deadline != null
                      ? l10n.securityBefore(context.formatDate(m.deadline!))
                      : null,
                  trailing: AppBadge(
                    label: m.enabled ? l10n.mfaOn : l10n.mfaOff,
                    tone: m.enabled ? AppTone.success : AppTone.neutral,
                  ),
                  showChevron: m.enabled && !m.isOwner,
                  onTap: m.enabled && !m.isOwner && !busy
                      ? () => _reset(context, ref, m)
                      : null,
                ),
            ],
          ),
          AppSpacing.gapLg,
          AppFootnote.hint(l10n.securityMembersNote),
        ],
      ),
    );
  }
}
