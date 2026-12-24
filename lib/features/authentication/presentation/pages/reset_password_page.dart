import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/new_password_fields.dart';

/// Écran 5 · Nouveau mot de passe.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(resetPasswordControllerProvider.notifier)
        .submit(_password.text);
    if (ok && mounted) context.go(AppRoutes.passwordUpdatedPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(resetPasswordControllerProvider);
    final bool loading = state.isLoading;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.forgotPasswordPath),
      title: l10n.authResetTitle,
      bottom: AppButton(
        label: l10n.authResetButton,
        isLoading: loading,
        onPressed: _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: NewPasswordFields(
            label: l10n.authNewPasswordLabel,
            password: _password,
            confirm: _confirm,
            enabled: !loading,
            onSubmitted: _submit,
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
