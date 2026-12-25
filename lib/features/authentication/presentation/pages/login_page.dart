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
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/sign_in_steps.dart';

/// Écran 2 · Connexion.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final SignInResult? result = await ref
        .read(signInControllerProvider.notifier)
        .start(email: _email.text, password: _password.text);
    if (result != null && mounted) openSignInStep(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(signInControllerProvider);
    final bool loading = state.isLoading;
    // Garde la demande en mémoire tant que cette page est ouverte, même dessous.
    ref.watch(signInFlowProvider);

    return AppFormPage(
      header: const AppBrandHeader(),
      title: l10n.authLoginTitle,
      subtitle: l10n.authLoginSubtitle,
      bottom: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            l10n.authNewCompanyPrompt,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          AppLink(
            label: l10n.authCreateCompanyLink,
            onPressed: () => context.push(AppRoutes.createCompanyPath),
          ),
        ],
      ),
      children: <Widget>[
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  label: l10n.authEmailLabel,
                  controller: _email,
                  enabled: !loading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.email],
                  validator: Validators.compose(<Validator>[
                    Validators.required,
                    Validators.email,
                  ]),
                ),
                AppSpacing.gapLg,
                AppPasswordField(
                  label: l10n.authPasswordLabel,
                  controller: _password,
                  enabled: !loading,
                  textInputAction: TextInputAction.done,
                  validator: Validators.required,
                  onSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppLink(
                    label: l10n.authForgotPasswordLink,
                    onPressed: loading
                        ? null
                        : () => context.push(AppRoutes.forgotPasswordPath),
                  ),
                ),
                AppSpacing.gapSm,
                AppButton(
                  label: l10n.authLoginButton,
                  isLoading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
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
