import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';

/// Sur quoi porte la responsabilité [type] : une liste vide vaut pour toute
/// l'entreprise ; `null` si l'on renonce.
Future<List<GroupRef>?> showExtentSheet(
  BuildContext context, {
  required RoleType type,
  required Set<String> chosen,
}) => showModalBottomSheet<List<GroupRef>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (BuildContext ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * 0.75,
    child: _Extent(type: type, chosen: chosen),
  ),
);

class _Extent extends ConsumerStatefulWidget {
  const _Extent({required this.type, required this.chosen});

  final RoleType type;
  final Set<String> chosen;

  @override
  ConsumerState<_Extent> createState() => _ExtentState();
}

class _ExtentState extends ConsumerState<_Extent> {
  late final Set<String> _chosen = <String>{...widget.chosen};

  bool get _companyAllowed => widget.type.extent != RoleExtent.groups;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.type.name, style: context.textStyles.titleLarge),
          AppSpacing.gapMd,
          Expanded(
            child: AppAsyncView<WorkGroups>(
              value: ref.watch(groupsProvider),
              onRetry: () => ref.invalidate(groupsProvider),
              builder: (BuildContext _, WorkGroups groups) {
                if (groups.items.isEmpty && !_companyAllowed) {
                  return AppEmptyState(
                    title: l10n.groupsEmpty,
                    message: l10n.groupsEmptyMessage,
                  );
                }
                return Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView(
                        children: <Widget>[
                          if (_companyAllowed)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.roleWholeCompany),
                              value: _chosen.isEmpty,
                              onChanged: (_) => setState(_chosen.clear),
                            ),
                          for (final WorkGroup g in groups.items)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(g.name),
                              subtitle: Text(g.members.names(l10n)),
                              value: _chosen.contains(g.id),
                              onChanged: (bool? on) => setState(
                                () => (on ?? false)
                                    ? _chosen.add(g.id)
                                    : _chosen.remove(g.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                    AppSpacing.gapMd,
                    AppButton(
                      label: l10n.commonConfirm,
                      onPressed: _chosen.isEmpty && !_companyAllowed
                          ? null
                          : () => Navigator.of(context).pop(<GroupRef>[
                              for (final WorkGroup g in groups.items)
                                if (_chosen.contains(g.id))
                                  (id: g.id, name: g.name),
                            ]),
                    ),
                  ],
                );
              },
            ),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
