import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_tone.dart';

/// Bandeau d'information ou d'erreur en ligne.
class AppBanner extends StatelessWidget {
  const AppBanner({required this.message, this.tone = AppTone.info, super.key});

  final String message;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = tone.colors(context);
    return Semantics(
      liveRegion: tone == AppTone.error,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
        child: Text(
          message,
          style: context.textStyles.labelMedium?.copyWith(
            color: fg,
            fontWeight: FontWeight.w400,
            height: 19 / 12,
          ),
        ),
      ),
    );
  }
}
