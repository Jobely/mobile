import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/code_entry.dart';

/// Écran 4 · Vérification du code.
class VerifyCodePage extends ConsumerStatefulWidget {
  const VerifyCodePage({super.key});

  @override
  ConsumerState<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends ConsumerState<VerifyCodePage> {
  String _code = '';

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool ok = await ref
        .read(verifyCodeControllerProvider.notifier)
        .submit(_code);
    if (ok && mounted) context.pushReplacement(AppRoutes.resetPasswordPath);
  }

  Future<bool> _resend() async {
    final String? email = ref.read(passwordResetFlowProvider).email;
    if (email == null) return false;
    return ref.read(requestResetControllerProvider.notifier).submit(email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String email = ref.watch(passwordResetFlowProvider).email ?? '';
    final AsyncValue<void> verify = ref.watch(verifyCodeControllerProvider);
    final AsyncValue<void> resend = ref.watch(requestResetControllerProvider);
    final bool loading = verify.isLoading;
    final Object? error = verify.hasError && !loading
        ? verify.error
        : (resend.hasError && !resend.isLoading ? resend.error : null);

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.forgotPasswordPath),
      title: l10n.authVerifyTitle,
      subtitle: l10n.authVerifySubtitle(email),
      bottom: AppButton(
        label: l10n.authVerifyButton,
        isLoading: loading,
        onPressed: _code.length == AppLimits.otpLength ? _submit : null,
      ),
      children: <Widget>[
        CodeEntry(
          enabled: !loading,
          canResend: !resend.isLoading,
          onChanged: (String v) => setState(() => _code = v),
          onResend: _resend,
        ),
        if (error != null) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: errorMessage(error, l10n)),
        ],
      ],
    );
  }
}
