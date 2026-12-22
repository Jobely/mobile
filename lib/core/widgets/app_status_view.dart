import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:flutter/material.dart';

/// Vue de résultat centrée : pastille d'icône, titre, message, contenu libre.
/// À placer dans `AppFormPage(centerContent: true)`.
class AppStatusView extends StatelessWidget {
  const AppStatusView({
    required this.icon,
    required this.tone,
    required this.title,
    this.message,
    this.extra,
    super.key,
  }) : _loading = false;

  /// Variante « en cours » : indicateur circulaire à la place de l'icône.
  const AppStatusView.loading({required this.title, this.message, super.key})
    : icon = null,
      tone = AppTone.info,
      extra = null,
      _loading = true;

  final IconData? icon;
  final AppTone tone;
  final String title;
  final String? message;
  final Widget? extra;
  final bool _loading;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = tone.colors(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (_loading)
          SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              color: context.colors.primary,
              backgroundColor: context.colors.primaryContainer,
            ),
          )
        else
          Container(
            width: AppDimensions.successBadge,
            height: AppDimensions.successBadge,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
            child: Icon(icon, size: 40, color: fg),
          ),
        AppSpacing.gapXl,
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            title,
            style: context.textStyles.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        if (message != null) ...<Widget>[
          AppSpacing.gapSm,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              message!,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (extra != null) ...<Widget>[AppSpacing.gapXl, extra!],
      ],
    );
  }
}
