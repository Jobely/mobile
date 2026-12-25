import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_text_styles.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';

/// Code reçu par e-mail, et « Renvoyer le code » après un délai.
class CodeEntry extends StatefulWidget {
  const CodeEntry({
    required this.onChanged,
    required this.onResend,
    this.enabled = true,
    this.canResend = true,
    super.key,
  });

  final ValueChanged<String> onChanged;

  /// Retourne `true` si un nouveau code est parti.
  final Future<bool> Function() onResend;
  final bool enabled;
  final bool canResend;

  @override
  State<CodeEntry> createState() => _CodeEntryState();
}

class _CodeEntryState extends State<CodeEntry> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _remaining = AppDurations.otpResendDelay.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() => _remaining = _remaining > 0 ? _remaining - 1 : 0);
      if (_remaining == 0) t.cancel();
    });
  }

  String _format(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _resend() async {
    if (await widget.onResend() && mounted) setState(_restart);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: <Widget>[
        AppOtpField(enabled: widget.enabled, onChanged: widget.onChanged),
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
                  onPressed: widget.canResend ? _resend : null,
                ),
        ),
      ],
    );
  }
}
