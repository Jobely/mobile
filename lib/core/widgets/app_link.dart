import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Lien textuel (14/600, couleur primaire).
class AppLink extends StatelessWidget {
  const AppLink({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: context.textStyles.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }
}
