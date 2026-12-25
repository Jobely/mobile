import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_brand.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_checkbox_field.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/core/widgets/app_second_factor_field.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/new_password_fields.dart';

/// Écran 17 · Activation du compte d'un collaborateur invité.
/// Le jeton vient du lien reçu par e-mail (`/activate#token=…`).
class ActivateAccountPage extends ConsumerStatefulWidget {
  const ActivateAccountPage({required this.token, super.key});

  final String token;

  @override
  ConsumerState<ActivateAccountPage> createState() =>
      _ActivateAccountPageState();
}

class _ActivateAccountPageState extends ConsumerState<ActivateAccountPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final TextEditingController _code = TextEditingController();
  bool _accepted = false;

  /// Le compte de l'invité est protégé : un code est exigé.
  bool _needsCode = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit(InvitationPreview invitation) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(activateAccountControllerProvider.notifier)
        .submit(
          token: widget.token,
          password: _password.text,
          privacyPolicyVersion: invitation.privacyPolicyVersion,
          code: _needsCode ? _code.text.trim() : null,
        );
    if (!mounted) return;
    if (ok) return context.go(AppRoutes.homePath);
    final Object? error = ref.read(activateAccountControllerProvider).error;
    if (error is AppFailure && error.type == AppFailureType.mfaCodeRequired) {
      setState(() => _needsCode = true);
    }
    if (error is AppFailure &&
        error.type == AppFailureType.privacyPolicyChanged) {
      // Nouvelle version à lire : la case est à cocher de nouveau.
      setState(() => _accepted = false);
      ref.invalidate(invitationPreviewProvider(widget.token));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<InvitationPreview> preview = ref.watch(
      invitationPreviewProvider(widget.token),
    );
    final AsyncValue<void> state = ref.watch(activateAccountControllerProvider);
    final bool loading = state.isLoading;

    return preview.when(
      loading: () => const Scaffold(body: AppLoader()),
      error: (Object error, StackTrace _) => Scaffold(
        body: AppFailureView(
          error: error,
          onRetry: () =>
              ref.invalidate(invitationPreviewProvider(widget.token)),
        ),
      ),
      data: (InvitationPreview data) => AppFormPage(
        header: const AppBrandHeader(),
        title: l10n.activateTitle,
        subtitle: data.accountExists
            ? l10n.activateSubtitleExisting(data.companyName)
            : l10n.activateSubtitle(data.companyName),
        bottom: AppButton(
          label: l10n.activateButton,
          isLoading: loading,
          onPressed: () => _submit(data),
        ),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  label: l10n.authEmailLabel,
                  controller: TextEditingController(text: data.email),
                  enabled: false,
                ),
                AppSpacing.gapLg,
                if (data.accountExists)
                  AppPasswordField(
                    label: l10n.authPasswordLabel,
                    controller: _password,
                    enabled: !loading,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.password],
                    validator: Validators.required,
                  )
                else
                  NewPasswordFields(
                    label: l10n.activateChoosePassword,
                    password: _password,
                    confirm: _confirm,
                    enabled: !loading,
                  ),
                if (_needsCode) ...<Widget>[
                  AppSpacing.gapLg,
                  AppSecondFactorField(controller: _code, enabled: !loading),
                ],
                AppSpacing.gapLg,
                AppCheckboxField(
                  // Nouvelle version de la politique : case décochée.
                  key: ValueKey<String?>(data.privacyPolicyVersion),
                  label: l10n.activateAcceptPrivacy,
                  value: _accepted,
                  enabled: !loading,
                  requiredMessage: l10n.validationRequired,
                  onChanged: (bool v) => _accepted = v,
                ),
                AppLink(
                  label: l10n.activateReadPrivacy,
                  onPressed: () => context.push(AppRoutes.privacyPath),
                ),
              ],
            ),
          ),
          if (state.hasError && !loading) ...<Widget>[
            AppSpacing.gapLg,
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(state.error!, l10n),
            ),
          ],
        ],
      ),
    );
  }
}
