import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Choix d'une à trois activités de l'entreprise, chacune dans une liste
/// déroulante. Une activité déjà choisie n'est plus proposée dans les autres.
class WorkCategoryField extends StatefulWidget {
  const WorkCategoryField({
    required this.offered,
    required this.current,
    required this.selected,
    required this.onChanged,
    required this.onRetry,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final AsyncValue<List<WorkCategory>> offered;

  /// Celles de la déclaration à corriger : permises même désactivées depuis.
  final List<WorkCategory> current;
  final List<WorkCategory> selected;
  final ValueChanged<List<WorkCategory>> onChanged;
  final VoidCallback onRetry;
  final String? errorText;
  final bool enabled;

  @override
  State<WorkCategoryField> createState() => _WorkCategoryFieldState();
}

class _WorkCategoryFieldState extends State<WorkCategoryField> {
  /// Une liste de plus, encore vide.
  bool _adding = false;

  void _choose(int index, WorkCategory chosen) {
    final List<WorkCategory> next = List<WorkCategory>.of(widget.selected);
    if (index < next.length) {
      next[index] = chosen;
    } else {
      next.add(chosen);
      _adding = false;
    }
    widget.onChanged(next);
  }

  void _remove(int index) {
    if (index < widget.selected.length) {
      widget.onChanged(List<WorkCategory>.of(widget.selected)..removeAt(index));
    } else {
      setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<List<WorkCategory>> offered = widget.offered;
    final List<WorkCategory> selected = widget.selected;
    final Map<String, WorkCategory> choices = <String, WorkCategory>{
      for (final WorkCategory c in <WorkCategory>[
        ...?offered.value,
        ...widget.current,
        ...selected,
      ])
        c.id: c,
    };
    final Set<String> taken = <String>{
      for (final WorkCategory c in selected) c.id,
    };
    // Toujours au moins une liste, même sans choix.
    final int fields = selected.isEmpty
        ? 1
        : selected.length +
              (_adding && selected.length < WorkCategory.maxPerEntry ? 1 : 0);
    final bool canAdd =
        widget.enabled &&
        selected.isNotEmpty &&
        fields == selected.length &&
        fields < WorkCategory.maxPerEntry &&
        choices.length > selected.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (choices.isEmpty && offered.isLoading)
          const AppLoader()
        else if (choices.isNotEmpty)
          for (int i = 0; i < fields; i++) ...<Widget>[
            if (i > 0) AppSpacing.gapMd,
            _field(
              context,
              i,
              value: i < selected.length ? selected[i].id : null,
              removable: fields > 1,
              options: <WorkCategory>[
                for (final WorkCategory c in choices.values)
                  if (!taken.contains(c.id) ||
                      (i < selected.length && selected[i].id == c.id))
                    c,
              ],
            ),
          ],
        if (canAdd)
          AppLink(
            label: l10n.declareActivityAnother,
            onPressed: () => setState(() => _adding = true),
          ),
        if (choices.length > 1) AppFootnote.hint(l10n.workCategoriesHint),
        if (offered.hasError && !offered.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.warning,
            message: errorMessage(offered.error!, l10n),
          ),
          AppSpacing.gapSm,
          AppButton(
            label: l10n.commonRetry,
            variant: AppButtonVariant.tertiary,
            onPressed: widget.onRetry,
          ),
        ],
      ],
    );
  }

  Widget _field(
    BuildContext context,
    int index, {
    required String? value,
    required bool removable,
    required List<WorkCategory> options,
  }) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: AppDropdown<String>(
            label: index == 0
                ? l10n.declareActivity
                : '${l10n.declareActivity} ${index + 1}',
            hint: l10n.declareActivityChoose,
            value: value,
            // La page exige une activité au moins, avec son propre message.
            isRequired: false,
            errorText: index == 0 ? widget.errorText : null,
            enabled: widget.enabled,
            items: <AppDropdownItem<String>>[
              for (final WorkCategory c in options)
                AppDropdownItem<String>(value: c.id, label: c.name),
            ],
            onChanged: (String? id) {
              if (id == null || id == value) return;
              _choose(
                index,
                options.firstWhere((WorkCategory c) => c.id == id),
              );
            },
          ),
        ),
        if (removable)
          IconButton(
            tooltip: l10n.declareActivityRemove,
            icon: const Icon(Icons.close_rounded),
            onPressed: widget.enabled ? () => _remove(index) : null,
          ),
      ],
    );
  }
}
