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
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Responsabilités confiées à une personne.
class EmployeeRolesPage extends ConsumerStatefulWidget {
  const EmployeeRolesPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  ConsumerState<EmployeeRolesPage> createState() => _EmployeeRolesPageState();
}

class _EmployeeRolesPageState extends ConsumerState<EmployeeRolesPage> {
  Set<AssignableRole>? _chosen;

  void _leave() =>
      context.popOrGo(AppRoutes.employeeLocation(widget.employeeId));

  Future<void> _save(Set<AssignableRole> roles) async {
    final bool ok = await ref
        .read(setRolesControllerProvider.notifier)
        .save(widget.employeeId, roles);
    if (ok && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(setRolesControllerProvider);
    final EmployeeFile? file = ref
        .watch(employeeFileProvider(widget.employeeId))
        .value;
    return AppAsyncView<RoleHolders>(
      value: ref.watch(rolesProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(rolesProvider),
      builder: (BuildContext _, RoleHolders holders) {
        final Set<AssignableRole> current = <AssignableRole>{
          for (final AssignableRole r in AssignableRole.values)
            if (holders[r]!.any(
              (RoleHolder h) => h.employeeId == widget.employeeId,
            ))
              r,
        };
        final Set<AssignableRole> chosen = _chosen ?? current;
        final bool changed =
            chosen.length != current.length || !chosen.containsAll(current);
        return AppFormPage(
          onBack: _leave,
          title: l10n.employeeRolesTitle,
          subtitle: file?.name,
          bottom: AppButton(
            label: l10n.commonSave,
            isLoading: action.isLoading,
            onPressed: changed ? () => _save(chosen) : null,
          ),
          children: <Widget>[
            AppListCard(
              children: <Widget>[
                for (final AssignableRole r in AssignableRole.values)
                  AppToggleRow(
                    label: r.label(l10n),
                    hint: r.hint(l10n),
                    value: chosen.contains(r),
                    onChanged: action.isLoading
                        ? null
                        : (bool on) => setState(
                            () => _chosen = <AssignableRole>{
                              for (final AssignableRole x
                                  in AssignableRole.values)
                                if (x == r ? on : chosen.contains(x)) x,
                            },
                          ),
                  ),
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
