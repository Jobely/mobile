import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/adjust_balance_sheet.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_account_view.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_request_list.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Absences d'un collaborateur, et ses soldes pour qui peut les corriger.
class MemberLeavePage extends ConsumerWidget {
  const MemberLeavePage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<EmployeeFile>(
      value: ref.watch(employeeFileProvider(employeeId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(employeeFileProvider(employeeId)),
      builder: (BuildContext context, EmployeeFile e) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.employeeLocation(employeeId)),
        title: l10n.memberLeaveTitle,
        subtitle: e.name,
        bottom: ref.can(AppPermissions.leaveReview) && !e.departed
            ? AppButton(
                label: l10n.memberLeaveRecord,
                icon: Icons.add_rounded,
                onPressed: () =>
                    context.push(AppRoutes.requestLeaveForLocation(employeeId)),
              )
            : null,
        children: <Widget>[
          if (ref.can(AppPermissions.leaveReview)) ...<Widget>[
            AppAsyncView<List<LeaveRequest>>(
              value: ref.watch(leaveRequestsProvider(employeeId)),
              onRetry: () => ref.invalidate(leaveRequestsProvider(employeeId)),
              builder: (_, List<LeaveRequest> requests) => LeaveRequestList(
                requests: requests,
                emptyMessage: l10n.memberLeaveEmpty,
              ),
            ),
            AppSpacing.gapXl,
          ],
          if (ref.can(AppPermissions.leaveAdjustBalance))
            AppAsyncView<LeaveAccount>(
              value: ref.watch(leaveAccountProvider(employeeId)),
              onRetry: () => ref.invalidate(leaveAccountProvider(employeeId)),
              builder: (_, LeaveAccount account) => _Account(account: account),
            ),
        ],
      ),
    );
  }
}

class _Account extends ConsumerWidget {
  const _Account({required this.account});

  final LeaveAccount account;

  Future<void> _adjust(BuildContext context, WidgetRef ref) async {
    final LeaveAdjustment? change = await showAdjustBalanceSheet(
      context,
      account,
    );
    if (change == null) return;
    await ref.read(leaveSetupControllerProvider.notifier).adjust(change);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(leaveSetupControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: l10n.homeLeaveBalance),
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapMd,
        ],
        LeaveBalanceCards(account: account),
        if (account.canAdjust && account.balances.isNotEmpty) ...<Widget>[
          AppSpacing.gapMd,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.leaveAdjust,
            isLoading: action.isLoading,
            onPressed: () => _adjust(context, ref),
          ),
        ],
        LeaveMovements(account: account),
      ],
    );
  }
}
