import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';
import 'package:jobely/core/widgets/app_second_factor_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/sign_in_steps.dart';

/// Deuxième étape de la connexion d'un compte protégé.
class SecondFactorPage extends ConsumerStatefulWidget {
  const SecondFactorPage({super.key});

  @override
  ConsumerState<SecondFactorPage> createState() => _SecondFactorPageState();
}

class _SecondFactorPageState extends ConsumerState<SecondFactorPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _recovery = TextEditingController();
  String _code = '';
  bool _useRecovery = false;

  @override
  void dispose() {
    _recovery.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_useRecovery && !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final SignInResult? result = await ref
        .read(secondFactorControllerProvider.notifier)
        .withCode(_useRecovery ? _recovery.text.trim() : _code);
    if (result != null && mounted) openSignInStep(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(secondFactorControllerProvider);
    final bool loading = state.isLoading;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.loginPath),
      title: l10n.mfaLoginTitle,
      subtitle: _useRecovery ? l10n.mfaLoginRecovery : l10n.mfaLoginSubtitle,
      bottom: AppButton(
        label: l10n.authLoginButton,
        isLoading: loading,
        onPressed: _useRecovery || _code.length == AppLimits.otpLength
            ? _submit
            : null,
      ),
      children: <Widget>[
        if (_useRecovery)
          Form(
            key: _formKey,
            child: AppSecondFactorField(
              controller: _recovery,
              enabled: !loading,
              recoveryOnly: true,
              onSubmitted: (_) => _submit(),
            ),
          )
        else
          AppOtpField(
            enabled: !loading,
            onChanged: (String v) => setState(() => _code = v),
          ),
        AppSpacing.gapSm,
        AppLink(
          label: _useRecovery ? l10n.mfaUseApp : l10n.mfaUseRecovery,
          onPressed: loading
              ? null
              : () => setState(() {
                  _useRecovery = !_useRecovery;
                  _code = '';
                }),
        ),
        if (state.hasError && !loading) ...<Widget>[
          AppSpacing.gapSm,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(state.error!, l10n),
          ),
        ],
        AppSpacing.gapLg,
        AppFootnote.hint(l10n.mfaLoginLost),
      ],
    );
  }
}
