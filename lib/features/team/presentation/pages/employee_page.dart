import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Écran 32 · Fiche collaborateur. La rémunération n'est jamais affichée ici :
/// elle exige la permission `payroll.view` et le module Paie.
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
      builder: (BuildContext _, EmployeeFile e) => AppFormPage(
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
                    Text(
                      e.jobTitle,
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
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(label: l10n.employeeTeam, value: e.teamName),
              AppSummaryEntry(
                label: l10n.employeeManager,
                value: e.managerName,
              ),
              AppSummaryEntry(
                label: l10n.employeeContract,
                value: e.contractLabel,
              ),
              AppSummaryEntry(
                label: l10n.employeeArrival,
                value: context.formatDate(e.arrivalDate),
              ),
              AppSummaryEntry(label: l10n.authEmailLabel, value: e.email),
            ],
          ),
          AppSpacing.gapMd,
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(
                label: l10n.employeeMonthHours,
                value: context.formatDuration(e.monthMinutes),
              ),
              AppSummaryEntry(
                label: l10n.homeLeaveBalance,
                value: l10n.daysCount(e.leaveBalanceDays),
              ),
              AppSummaryEntry(
                label: l10n.employeeDisputed,
                value: '${e.disputedCount}',
              ),
            ],
          ),
          AppSpacing.gapMd,
          PermissionGate(
            permission: AppPermissions.payrollView,
            fallback: AppCard(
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
            child: AppCard(
              child: Text(
                l10n.employeeCompensationInPayroll,
                style: context.textStyles.bodyMedium,
              ),
            ),
          ),
          AppSpacing.gapLg,
          AppFootnote(l10n.employeePrivacyNote),
        ],
      ),
    );
  }
}
