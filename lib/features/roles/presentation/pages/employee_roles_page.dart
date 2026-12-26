import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';
import 'package:jobely/features/roles/presentation/widgets/extent_sheet.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Responsabilités confiées à une personne, sur toute l'entreprise ou sur des
/// groupes.
class EmployeeRolesPage extends ConsumerStatefulWidget {
  const EmployeeRolesPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  ConsumerState<EmployeeRolesPage> createState() => _EmployeeRolesPageState();
}

class _EmployeeRolesPageState extends ConsumerState<EmployeeRolesPage> {
  RoleChoices? _chosen;

  /// Noms des groupes choisis pendant la saisie.
  final Map<String, String> _groupNames = <String, String>{};

  void _leave() =>
      context.popOrGo(AppRoutes.employeeLocation(widget.employeeId));

  Future<void> _save(RoleChoices choices) async {
    final bool ok = await ref
        .read(rolesControllerProvider.notifier)
        .setRoles(widget.employeeId, choices);
    if (ok && mounted) _leave();
  }

  RoleChoices _current(List<RoleType> types) => <String, Set<String>>{
    for (final RoleType t in types)
      for (final RoleHolder h in t.holders)
        if (h.employeeId == widget.employeeId)
          t.code: <String>{for (final GroupRef g in h.groups) g.id},
  };

  static bool _same(RoleChoices a, RoleChoices b) =>
      a.length == b.length &&
      a.entries.every(
        (MapEntry<String, Set<String>> e) =>
            b[e.key]?.length == e.value.length &&
            b[e.key]!.containsAll(e.value),
      );

  void _set(RoleChoices chosen, RoleType type, Set<String>? groups) => setState(
    () => _chosen = <String, Set<String>>{
      for (final MapEntry<String, Set<String>> e in chosen.entries)
        if (e.key != type.code) e.key: e.value,
      if (groups != null) type.code: groups,
    },
  );

  Future<void> _chooseExtent(RoleChoices chosen, RoleType type) async {
    final List<GroupRef>? groups = await showExtentSheet(
      context,
      type: type,
      chosen: chosen[type.code] ?? const <String>{},
    );
    if (groups == null || !mounted) return;
    for (final GroupRef g in groups) {
      _groupNames[g.id] = g.name;
    }
    _set(chosen, type, <String>{for (final GroupRef g in groups) g.id});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(rolesControllerProvider);
    final EmployeeFile? file = ref
        .watch(employeeFileProvider(widget.employeeId))
        .value;
    return AppAsyncView<List<RoleType>>(
      value: ref.watch(rolesProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(rolesProvider),
      builder: (BuildContext _, List<RoleType> types) {
        final RoleChoices current = _current(types);
        final RoleChoices chosen = _chosen ?? current;
        final Map<String, String> names = <String, String>{
          for (final RoleType t in types)
            for (final RoleHolder h in t.holders)
              for (final GroupRef g in h.groups) g.id: g.name,
          ..._groupNames,
        };
        return AppFormPage(
          onBack: _leave,
          title: l10n.employeeRolesTitle,
          subtitle: file?.name,
          bottom: AppButton(
            label: l10n.commonSave,
            isLoading: action.isLoading,
            onPressed: _same(chosen, current) ? null : () => _save(chosen),
          ),
          children: <Widget>[
            AppListCard(
              children: <Widget>[
                for (final RoleType t in types)
                  // Un type désactivé ne se confie plus.
                  if (t.active || current.containsKey(t.code)) ...<Widget>[
                    AppToggleRow(
                      label: t.name,
                      hint: t.active ? t.hint(l10n) : l10n.roleDisabledHint,
                      value: chosen.containsKey(t.code),
                      onChanged: action.isLoading
                          ? null
                          : (bool on) {
                              if (!on) {
                                _set(chosen, t, null);
                              } else if (t.extent == RoleExtent.groups) {
                                _chooseExtent(chosen, t);
                              } else {
                                _set(chosen, t, const <String>{});
                              }
                            },
                    ),
                    if (chosen.containsKey(t.code) &&
                        t.extent != RoleExtent.company)
                      AppListRow(
                        title: l10n.roleExtent,
                        subtitle: chosen[t.code]!.isEmpty
                            ? l10n.roleWholeCompany
                            : <String>[
                                for (final String id in chosen[t.code]!)
                                  ?names[id],
                              ].join(', '),
                        showChevron: true,
                        onTap: action.isLoading
                            ? null
                            : () => _chooseExtent(chosen, t),
                      ),
                  ],
              ],
            ),
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
            ],
            AppSpacing.gapLg,
            AppFootnote(l10n.employeeRolesNote),
          ],
        );
      },
    );
  }
}
