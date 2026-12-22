import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_text_styles.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Saisie d'un code à usage unique : une case par chiffre, collage supporté.
class AppOtpField extends StatefulWidget {
  const AppOtpField({
    required this.onChanged,
    this.length = AppLimits.otpLength,
    this.enabled = true,
    super.key,
  });

  final int length;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _nodes = List<FocusNode>.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code =>
      _controllers.map((TextEditingController c) => c.text).join();

  void _onChanged(int index, String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      // Collage (ou saisie automatique) de plusieurs chiffres.
      for (int i = 0; i < digits.length && index + i < widget.length; i++) {
        _controllers[index + i].text = digits[i];
      }
      final int last = (index + digits.length).clamp(0, widget.length - 1);
      _nodes[last].requestFocus();
    } else {
      _controllers[index].text = digits;
      if (digits.isNotEmpty && index < widget.length - 1) {
        _nodes[index + 1].requestFocus();
      }
    }
    widget.onChanged(_code);
  }

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _nodes[index - 1].requestFocus();
      widget.onChanged(_code);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List<Widget>.generate(widget.length, (int i) {
        return SizedBox(
          width: AppDimensions.otpBoxWidth,
          child: Focus(
            onKeyEvent: (FocusNode _, KeyEvent e) => _onKey(i, e),
            child: Semantics(
              label: context.l10n.authOtpDigitLabel(i + 1),
              textField: true,
              child: TextField(
                controller: _controllers[i],
                focusNode: _nodes[i],
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                autofillHints: i == 0
                    ? const <String>[AutofillHints.oneTimeCode]
                    : null,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: context.textStyles.titleLarge?.copyWith(
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (String v) => _onChanged(i, v),
              ),
            ),
          ),
        );
      }),
    );
  }
}
