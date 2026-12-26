import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 32 · Fiche collaborateur. La rémunération n'est jamais affichée ici :
/// elle s'ouvre à part, et chaque consultation est journalisée.
class EmployeePage extends ConsumerWidget {
  const EmployeePage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<EmployeeFile> file = ref.watch(
      employeeFileProvider(employeeId),
    );

    return AppAsyncView<EmployeeFile>(
      value: file,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(employeeFileProvider(employeeId)),
      builder: (BuildContext _, EmployeeFile e) {
        final Set<String> leaders = <String>{
          for (final ({String name, List<String> leaders}) g in e.groups)
            ...g.leaders,
        };
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.teamPath),
          children: <Widget>[
            Row(
              children: <Widget>[
                AppAvatar(name: e.name, size: AppDimensions.avatarLg),
                AppSpacing.gapLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(e.name, style: context.textStyles.headlineMedium),
                      if (e.jobTitle != null)
                        Text(
                          e.jobTitle!,
                          style: context.textStyles.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapXl,
            if (e.departed) ...<Widget>[
              _Departed(employee: e),
              AppSpacing.gapMd,
            ],
            AppSummaryCard(
              entries: <AppSummaryEntry>[
                if (e.teamName != null)
                  AppSummaryEntry(label: l10n.employeeTeam, value: e.teamName!),
                AppSummaryEntry(
                  label: l10n.groupsTitle,
                  value: e.groups.isEmpty
                      ? l10n.groupsEmpty
                      : <String>[
                          for (final ({String name, List<String> leaders}) g
                              in e.groups)
                            g.name,
                        ].join(', '),
                ),
                AppSummaryEntry(
                  label: l10n.groupLeaders,
                  value: leaders.isEmpty
                      ? l10n.groupNoLeader
                      : leaders.join(', '),
                ),
                if (e.contractLabel != null)
                  AppSummaryEntry(
                    label: l10n.employeeContract,
                    value: e.contractLabel!,
                  ),
                if (e.arrivalDate != null)
                  AppSummaryEntry(
                    label: l10n.employeeArrival,
                    value: context.formatDate(e.arrivalDate!),
                  ),
                if (e.email != null)
                  AppSummaryEntry(label: l10n.authEmailLabel, value: e.email!),
              ],
            ),
            AppSpacing.gapMd,
            if (e.monthMinutes != null ||
                e.leaveBalanceDays != null) ...<Widget>[
              AppSummaryCard(
                entries: <AppSummaryEntry>[
                  if (e.monthMinutes != null)
                    AppSummaryEntry(
                      label: l10n.employeeMonthHours,
                      value: context.formatDuration(e.monthMinutes!),
                    ),
                  if (e.leaveBalanceDays != null)
                    AppSummaryEntry(
                      label: l10n.homeLeaveBalance,
                      value: l10n.daysCount(e.leaveBalanceDays!),
                    ),
                  if (e.disputedCount != null)
                    AppSummaryEntry(
                      label: l10n.employeeDisputed,
                      value: '${e.disputedCount}',
                    ),
                ],
              ),
              AppSpacing.gapMd,
            ],
            ..._actions(context, ref, e),
            if (!ref.can(AppPermissions.payrollEstimateView))
              AppCard(
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.lock_outline_rounded,
                      color: context.colors.onSurfaceVariant,
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: Text(
                        l10n.employeeCompensation,
                        style: context.textStyles.bodyMedium,
                      ),
                    ),
                    Text(
                      l10n.employeeRestricted,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            AppSpacing.gapLg,
            AppFootnote(l10n.employeePrivacyNote),
          ],
        );
      },
    );
  }

  List<Widget> _actions(BuildContext context, WidgetRef ref, EmployeeFile e) {
    final l10n = context.l10n;
    final List<Widget> rows = <Widget>[
      if (e.monthMinutes != null)
        AppListRow(
          title: l10n.memberHoursAction,
          leading: const AppIconBadge(icon: Icons.schedule_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.memberHoursLocation(e.id)),
        ),
      if (ref.can(AppPermissions.leaveReview) ||
          ref.can(AppPermissions.leaveAdjustBalance))
        AppListRow(
          title: l10n.memberLeaveTitle,
          leading: const AppIconBadge(icon: Icons.beach_access_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.memberLeaveLocation(e.id)),
        ),
      if (ref.can(AppPermissions.payrollEstimateView))
        AppListRow(
          title: l10n.employeeCompensation,
          leading: const AppIconBadge(icon: Icons.payments_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.memberCompensationLocation(e.id)),
        ),
      if (ref.can(AppPermissions.organizationManage) && !e.departed)
        AppListRow(
          title: l10n.groupsManage,
          leading: const AppIconBadge(icon: Icons.supervisor_account_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.groupsPath),
        ),
      if (ref.can(AppPermissions.rolesAssign) && !e.departed)
        AppListRow(
          title: l10n.employeeRolesTitle,
          leading: const AppIconBadge(icon: Icons.verified_user_outlined),
          showChevron: true,
          onTap: () => context.push(AppRoutes.employeeRolesLocation(e.id)),
        ),
      if (ref.can(AppPermissions.employeesArchive) && !e.departed)
        AppListRow(
          title: l10n.departureTitle,
          leading: const AppIconBadge(icon: Icons.logout_rounded),
          showChevron: true,
          onTap: () => context.push(AppRoutes.departureLocation(e.id)),
        ),
    ];
    if (rows.isEmpty) return const <Widget>[];
    return <Widget>[AppListCard(children: rows), AppSpacing.gapMd];
  }
}

/// Fiche d'un collaborateur parti, et sa réintégration.
class _Departed extends ConsumerWidget {
  const _Departed({required this.employee});

  final EmployeeFile employee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(memberStatusControllerProvider);
    final DateTime? left = employee.departureDate;
    return Column(
      children: <Widget>[
        AppBanner(
          message: left == null
              ? l10n.departedNoDate
              : l10n.departedOn(context.formatDate(left)),
        ),
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppSpacing.gapMd,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
        ],
        if (ref.can(AppPermissions.employeesArchive)) ...<Widget>[
          AppSpacing.gapMd,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.restoreAction,
            isLoading: action.isLoading,
            onPressed: () async {
              final bool ok = await AppDialog.confirm(
                context,
                title: l10n.restoreConfirmTitle(employee.name),
                message: l10n.restoreConfirmMessage,
                confirmLabel: l10n.restoreAction,
              );
              if (ok) {
                await ref
                    .read(memberStatusControllerProvider.notifier)
                    .restore(employee.id);
              }
            },
          ),
        ],
      ],
    );
  }
}
