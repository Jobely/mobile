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

/// Écran 3 · Mot de passe oublié.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(requestResetControllerProvider.notifier)
        .submit(_email.text);
    if (ok && mounted) context.push(AppRoutes.verifyCodePath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(requestResetControllerProvider);
    final bool loading = state.isLoading;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.loginPath),
      title: l10n.authForgotTitle,
      subtitle: l10n.authForgotSubtitle,
      bottom: AppButton(
        label: l10n.authSendCode,
        isLoading: loading,
        onPressed: _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: AppTextField(
            label: l10n.authEmailLabel,
            controller: _email,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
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
