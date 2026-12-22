import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_text_styles.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

/// Écran 4 · Vérification du code.
class VerifyCodePage extends ConsumerStatefulWidget {
  const VerifyCodePage({super.key});

  @override
  ConsumerState<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends ConsumerState<VerifyCodePage> {
  String _code = '';
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = AppDurations.otpResendDelay.inSeconds;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() => _remaining = _remaining > 0 ? _remaining - 1 : 0);
      if (_remaining == 0) t.cancel();
    });
  }

  String _format(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool ok = await ref
        .read(verifyCodeControllerProvider.notifier)
        .submit(_code);
    if (ok && mounted) context.pushReplacement(AppRoutes.resetPasswordPath);
  }

  Future<void> _resend() async {
    final String? email = ref.read(passwordResetFlowProvider).email;
    if (email == null) return;
    final bool ok = await ref
        .read(requestResetControllerProvider.notifier)
        .submit(email);
    if (ok && mounted) {
      setState(() => _remaining = AppDurations.otpResendDelay.inSeconds);
      _startTimer();
    }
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
        AppOtpField(
          enabled: !loading,
          onChanged: (String v) => setState(() => _code = v),
        ),
        AppSpacing.gapLg,
        Center(
          child: _remaining > 0
              ? Text(
                  l10n.authResendIn(_format(_remaining)),
                  style: context.textStyles.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                )
              : AppLink(
                  label: l10n.authResendCode,
                  onPressed: resend.isLoading ? null : _resend,
                ),
        ),
        if (error != null) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: errorMessage(error, l10n)),
        ],
      ],
    );
  }
}
