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
import 'package:jobely/core/widgets/app_brand.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/new_password_fields.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Changement de mot de passe : volontaire (profil), ou imposé à la première
/// connexion avec un mot de passe provisoire. Le serveur refuse alors toute
/// autre action ; cet écran ne fait que l'expliquer.
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  /// Fixé à l'ouverture : la session change dès que le serveur a accepté.
  late final bool _imposed =
      ref.read(sessionProvider)?.passwordChangeRequired ?? false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String done = context.l10n.changePasswordDone;
    final bool ok = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          current: _imposed ? null : _current.text,
          newPassword: _password.text,
        );
    if (!ok || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(done)));
    if (_imposed) {
      context.go(AppRoutes.homePath);
    } else {
      context.popOrGo(AppRoutes.profilePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(changePasswordControllerProvider);
    final bool loading = state.isLoading;

    return AppFormPage(
      onBack: _imposed ? null : () => context.popOrGo(AppRoutes.profilePath),
      header: _imposed ? const AppBrandHeader() : null,
      title: _imposed
          ? l10n.activateChoosePassword
          : l10n.profileChangePassword,
      subtitle: _imposed
          ? l10n.changePasswordImposed
          : l10n.changePasswordOtherSessions,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            label: l10n.changePasswordButton,
            isLoading: loading,
            onPressed: _submit,
          ),
          if (_imposed) ...<Widget>[AppSpacing.gapSm, const SignOutButton()],
        ],
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!_imposed) ...<Widget>[
                AppPasswordField(
                  label: l10n.changePasswordCurrent,
                  controller: _current,
                  enabled: !loading,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.password],
                  validator: Validators.required,
                ),
                AppSpacing.gapLg,
              ],
              NewPasswordFields(
                label: l10n.authNewPasswordLabel,
                password: _password,
                confirm: _confirm,
                enabled: !loading,
                onSubmitted: _submit,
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
    );
  }
}
