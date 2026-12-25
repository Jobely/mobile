import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_requirement_item.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';
import 'package:jobely/features/security/presentation/pages/recovery_codes_page.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';
import 'package:jobely/features/security/presentation/widgets/second_factor_dialog.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Double authentification de son compte. Seule page ouverte, avec l'activation,
/// quand l'entreprise l'exige et que le délai est passé.
class MfaPage extends ConsumerWidget {
  const MfaPage({super.key});

  Future<void> _renew(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final List<String>? codes = await askSecondFactor<List<String>>(
      context,
      title: l10n.mfaRenew,
      message: l10n.mfaRenewMessage,
      confirmLabel: l10n.commonContinue,
      action: (SecurityController c, String code) => c.renewRecoveryCodes(code),
    );
    if (codes == null || !context.mounted) return;
    await showRecoveryCodes(context, codes);
    if (context.mounted) ref.invalidate(mfaStatusProvider);
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final bool? done = await askSecondFactor<bool>(
      context,
      title: l10n.mfaDisable,
      message: l10n.mfaDisableMessage,
      confirmLabel: l10n.mfaDisable,
      action: (SecurityController c, String code) async =>
          await c.disableMfa(code) ? true : null,
    );
    if (done == null || !context.mounted) return;
    ref.invalidate(mfaStatusProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.mfaDisabledDone)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<MfaStatus>(
      value: ref.watch(mfaStatusProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(mfaStatusProvider),
      builder: (BuildContext _, MfaStatus mfa) => AppFormPage(
        onBack: mfa.setupRequired
            ? null
            : () => context.popOrGo(AppRoutes.profilePath),
        title: l10n.profileTwoFactor,
        subtitle: mfa.enabled ? l10n.mfaOnSubtitle : l10n.mfaOffSubtitle,
        bottom: mfa.enabled
            ? null
            : AppButton(
                label: l10n.mfaEnable,
                onPressed: () async {
                  await context.push(AppRoutes.mfaSetupPath);
                  if (context.mounted) ref.invalidate(mfaStatusProvider);
                },
              ),
        children: mfa.enabled
            ? <Widget>[
                AppBanner(
                  tone: mfa.recoveryCodesLeft < 3
                      ? AppTone.warning
                      : AppTone.success,
                  message: l10n.mfaCodesLeft(mfa.recoveryCodesLeft),
                ),
                AppSpacing.gapXl,
                AppListCard(
                  children: <Widget>[
                    AppListRow(
                      title: l10n.mfaRenew,
                      subtitle: l10n.mfaRenewHint,
                      showChevron: true,
                      onTap: () => _renew(context, ref),
                    ),
                    AppListRow(
                      title: l10n.mfaDisable,
                      subtitle: l10n.mfaDisableHint,
                      showChevron: true,
                      onTap: () => _disable(context, ref),
                    ),
                  ],
                ),
                AppSpacing.gapLg,
                AppFootnote.hint(l10n.mfaLost),
              ]
            : <Widget>[
                if (mfa.setupRequired || mfa.deadline != null) ...<Widget>[
                  AppBanner(
                    tone: AppTone.warning,
                    message: mfa.setupRequired
                        ? l10n.mfaRequiredNow
                        : l10n.mfaDeadlineNotice(
                            context.formatDate(mfa.deadline!),
                          ),
                  ),
                  AppSpacing.gapLg,
                ],
                for (final String step in <String>[
                  l10n.mfaStepApp,
                  l10n.mfaStepLogin,
                  l10n.mfaStepCodes,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AppRequirementItem(label: step, isMet: true),
                  ),
                if (mfa.setupRequired) ...<Widget>[
                  AppSpacing.gapXl,
                  const SignOutButton(),
                ],
              ],
      ),
    );
  }
}
