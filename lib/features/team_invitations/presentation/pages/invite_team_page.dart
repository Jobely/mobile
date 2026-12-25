import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_error_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_progress_bar.dart';
import 'package:jobely/core/widgets/app_step_progress.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/email_unverified_banner.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/presentation/providers/invitation_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Écran 16 · Invitation de l'équipe (étape 3 sur 3).
class InviteTeamPage extends ConsumerStatefulWidget {
  const InviteTeamPage({super.key});

  @override
  ConsumerState<InviteTeamPage> createState() => _InviteTeamPageState();
}

class _InviteTeamPageState extends ConsumerState<InviteTeamPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  String? _roleId;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit({bool asLink = false}) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ({String? link})? sent = await ref
        .read(sendInvitationControllerProvider.notifier)
        .submit(
          InvitationDraft(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            email: _email.text.trim(),
            roleId: _roleId!,
            asLink: asLink,
          ),
        );
    if (sent == null || !mounted) return;
    _firstName.clear();
    _lastName.clear();
    _email.clear();
    _formKey.currentState?.reset(); // pas d'erreur sur un formulaire vidé
    if (sent.link case final String link) await _showLink(link);
  }

  /// Le serveur ne garde pas le lien : il n'est affiché qu'ici, une fois.
  Future<void> _showLink(String link) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialog) => AlertDialog(
      title: Text(context.l10n.inviteLinkTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(context.l10n.inviteLinkMessage),
          AppSpacing.gapMd,
          SelectableText(link),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(context.l10n.commonClose),
        ),
        FilledButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: link));
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.inviteLinkCopied)),
            );
          },
          child: Text(context.l10n.inviteLinkCopy),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<InvitationOverview> overview = ref.watch(
      invitationOverviewProvider,
    );

    return overview.when(
      skipLoadingOnReload: true,
      loading: () => const Scaffold(body: AppLoader()),
      error: (Object error, StackTrace _) => Scaffold(
        appBar: AppBar(),
        body: AppErrorState(
          message: errorMessage(error, l10n),
          onRetry: () => ref.invalidate(invitationOverviewProvider),
        ),
      ),
      data: (InvitationOverview data) {
        _roleId ??= data.defaultRoleId ?? data.roles.firstOrNull?.id;
        final AsyncValue<void> send = ref.watch(
          sendInvitationControllerProvider,
        );
        final bool loading = send.isLoading;
        final int? limit = data.seatLimit;
        final bool fromApp = ModalRoute.canPopOf(context) ?? false;

        return AppFormPage(
          // Ouvert depuis l'accueil : ce n'est plus une étape de l'inscription.
          onBack: fromApp ? () => context.pop() : null,
          header: fromApp ? null : const AppStepProgress(current: 3, total: 3),
          title: l10n.inviteTitle,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppButton(
                label: l10n.inviteSend,
                isLoading: loading,
                onPressed: data.isFull ? null : _submit,
              ),
              AppSpacing.gapSm,
              AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.inviteShareLink,
                onPressed: data.isFull || loading
                    ? null
                    : () => _submit(asLink: true),
              ),
              if (!fromApp) ...<Widget>[
                AppSpacing.gapSm,
                AppButton(
                  variant: AppButtonVariant.tertiary,
                  label: l10n.inviteSkip,
                  onPressed: () => context.go(AppRoutes.homePath),
                ),
              ],
            ],
          ),
          children: <Widget>[
            const EmailUnverifiedBanner(),
            AppCard(
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.inviteCapacityLabel,
                          style: context.textStyles.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        limit == null
                            ? '${data.usedSeats}'
                            : l10n.inviteCapacityValue(data.usedSeats, limit),
                        style: context.textStyles.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (limit != null && limit > 0) ...<Widget>[
                    AppSpacing.gapSm,
                    AppProgressBar(
                      value: data.usedSeats / limit,
                      height: 8,
                      trackColor: context.colors.primaryContainer,
                    ),
                  ],
                ],
              ),
            ),
            if (data.isFull) ...<Widget>[
              AppSpacing.gapMd,
              AppBanner(
                tone: AppTone.warning,
                message: l10n.failurePlanLimitReached,
              ),
            ],
            AppSpacing.gapLg,
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppTextField(
                    label: l10n.firstNameLabel,
                    controller: _firstName,
                    enabled: !loading && !data.isFull,
                    textInputAction: TextInputAction.next,
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.lastNameLabel,
                    controller: _lastName,
                    enabled: !loading && !data.isFull,
                    textInputAction: TextInputAction.next,
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.inviteEmailLabel,
                    controller: _email,
                    enabled: !loading && !data.isFull,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: Validators.compose(<Validator>[
                      Validators.required,
                      Validators.email,
                    ]),
                    onSubmitted: (_) => data.isFull ? null : _submit(),
                  ),
                  AppSpacing.gapLg,
                  if (data.roles.length > 1)
                    AppDropdown<String>(
                      label: l10n.inviteRoleLabel,
                      enabled: !loading && !data.isFull,
                      value: _roleId,
                      items: <AppDropdownItem<String>>[
                        for (final InvitableRole r in data.roles)
                          AppDropdownItem<String>(value: r.id, label: r.label),
                      ],
                      onChanged: (String? id) => setState(() => _roleId = id),
                    )
                  else
                    AppFootnote(l10n.inviteRoleNote),
                ],
              ),
            ),
            if (send.hasError && !loading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(send.error!, l10n),
              ),
            ],
            if (data.invitations.isNotEmpty) ...<Widget>[
              AppSpacing.gapLg,
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  children: <Widget>[
                    for (
                      int i = 0;
                      i < data.invitations.length;
                      i++
                    ) ...<Widget>[
                      if (i > 0) const Divider(),
                      _InvitationRow(invitation: data.invitations[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({required this.invitation});

  final TeamInvitation invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, AppTone tone) = switch (invitation.status) {
      InvitationStatus.accepted => (l10n.inviteStatusAccepted, AppTone.success),
      InvitationStatus.pending => (l10n.inviteStatusPending, AppTone.warning),
      InvitationStatus.expired => (l10n.inviteStatusExpired, AppTone.error),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (invitation.displayName != null)
                  Text(
                    invitation.displayName!,
                    style: context.textStyles.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  invitation.email,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          AppBadge(label: label, tone: tone),
        ],
      ),
    );
  }
}
