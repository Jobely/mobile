import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Sélecteur à segments (ex. Mensuel / Annuel).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.colors.outlineVariant,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: <Widget>[
          for (final AppSegment<T> segment in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: segment.value == selected,
                label: segment.label,
                child: InkWell(
                  borderRadius: AppRadius.smAll,
                  onTap: () => onChanged(segment.value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: segment.value == selected
                          ? context.colors.surface
                          : null,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        segment.label,
                        textAlign: TextAlign.center,
                        style: context.textStyles.bodyMedium?.copyWith(
                          fontWeight: segment.value == selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: segment.value == selected
                              ? context.colors.onSurface
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
