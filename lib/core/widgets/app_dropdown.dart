import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

class AppDropdownItem<T> {
  const AppDropdownItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// Liste déroulante : libellé au-dessus du champ, comme [AppTextField].
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.isRequired = true,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final String label;
  final String? hint;
  final List<AppDropdownItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool isRequired;
  final bool enabled;

  /// Erreur décidée par la page, en plus du champ obligatoire.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ExcludeSemantics(
          child: Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        AppSpacing.gapXs,
        Semantics(
          label: label,
          child: DropdownButtonFormField<T>(
            key: ValueKey<T?>(value),
            initialValue: value,
            isExpanded: true,
            icon: const Icon(Icons.expand_more_rounded),
            style: context.textStyles.bodyLarge,
            decoration: InputDecoration(hintText: hint, errorText: errorText),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: isRequired
                ? (T? v) => v == null ? context.l10n.validationRequired : null
                : null,
            items: <DropdownMenuItem<T>>[
              for (final AppDropdownItem<T> item in items)
                DropdownMenuItem<T>(value: item.value, child: Text(item.label)),
            ],
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}
