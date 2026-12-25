import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Changement d'une adresse déjà vérifiée : envoie un code à la nouvelle, puis
/// laisse la place à la saisie du code.
class ChangeEmailPage extends ConsumerStatefulWidget {
  const ChangeEmailPage({super.key});

  @override
  ConsumerState<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends ConsumerState<ChangeEmailPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final String newEmail = _email.text.trim().toLowerCase();
    final bool ok = await runWithPassword(
      context,
      action: () async =>
          await ref
              .read(sendEmailCodeControllerProvider.notifier)
              .submit(newEmail: newEmail) !=
          null,
      failure: () => ref.read(sendEmailCodeControllerProvider).error,
    );
    if (ok && mounted) context.pushReplacement(AppRoutes.verifyEmailPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(sendEmailCodeControllerProvider);
    final bool loading = state.isLoading;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.profilePath),
      title: l10n.emailChangePageTitle,
      subtitle: l10n.emailChangePageMessage(
        ref.watch(sessionProvider)?.email ?? '',
      ),
      bottom: AppButton(
        label: l10n.authSendCode,
        isLoading: loading,
        onPressed: _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: AppTextField(
            label: l10n.emailNewLabel,
            controller: _email,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.compose(<Validator>[
              Validators.required,
              Validators.email,
            ]),
            onSubmitted: (_) => _submit(),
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
    );
  }
}
