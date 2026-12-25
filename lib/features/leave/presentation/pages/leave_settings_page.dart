import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Organisation des congés : Jobely propose, l'entreprise décide.
class LeaveSettingsPage extends ConsumerWidget {
  const LeaveSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(leaveSetupControllerProvider);
    return AppAsyncView<LeaveSettings>(
      value: ref.watch(leaveSettingsProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(leaveSettingsProvider),
      builder: (BuildContext context, LeaveSettings data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.teamPath),
        title: l10n.leaveSettingsTitle,
        subtitle: l10n.leaveSettingsIntro,
        children: <Widget>[
          if (action.hasError && !action.isLoading) ...<Widget>[
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(action.error!, l10n),
            ),
            AppSpacing.gapLg,
          ],
          AppSectionHeader(title: l10n.leaveTypesTitle),
          AppListCard(
            children: <Widget>[
              for (final LeaveTypeRules t in data.types)
                AppListRow(
                  title: t.name,
                  subtitle: <String>[
                    if (t.needsApproval)
                      l10n.leaveRuleApproval
                    else
                      l10n.leaveRuleDeclaration,
                    if (!t.isPaid) l10n.leaveRuleUnpaid,
                    if (t.daysPerMonth != null)
                      l10n.leavePerMonth(context.formatDays(t.daysPerMonth!)),
                  ].join(' · '),
                  trailing: t.isActive
                      ? null
                      : AppBadge(label: l10n.leaveTypeInactive),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.leaveTypeLocation(t.id!)),
                ),
            ],
          ),
          AppSpacing.gapMd,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.leaveTypeAdd,
            icon: Icons.add_rounded,
            onPressed: () => context.push(
              AppRoutes.leaveTypeLocation(AppRoutes.newLeaveType),
            ),
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.leaveWorkingDays),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (int day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(context.formatWeekdayName(day)),
                  selected: data.workingDays.contains(day),
                  selectedColor: context.colors.primaryContainer,
                  // Il faut garder au moins un jour.
                  onSelected:
                      action.isLoading ||
                          (data.workingDays.length == 1 &&
                              data.workingDays.contains(day))
                      ? null
                      : (bool on) => ref
                            .read(leaveSetupControllerProvider.notifier)
                            .saveWorkingDays(<int>[
                              for (int d = 1; d <= 7; d++)
                                if (d == day
                                    ? on
                                    : data.workingDays.contains(d))
                                  d,
                            ]),
                ),
            ],
          ),
          AppSpacing.gapSm,
          AppFootnote(l10n.leaveWorkingDaysHint),
          AppSpacing.gapXl,
          AppListCard(
            children: <Widget>[
              AppListRow(
                title: l10n.holidaysTitle,
                leading: const AppIconBadge(icon: Icons.celebration_outlined),
                showChevron: true,
                onTap: () => context.push(AppRoutes.holidaysPath),
              ),
              if (ref.can(AppPermissions.leaveAdjustBalance))
                AppListRow(
                  title: l10n.yearEndTitle,
                  leading: const AppIconBadge(
                    icon: Icons.event_repeat_outlined,
                  ),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.yearEndPath),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
