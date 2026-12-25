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
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/adjust_balance_sheet.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_account_view.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Soldes d'un collaborateur : solde de départ et corrections motivées.
class MemberLeavePage extends ConsumerWidget {
  const MemberLeavePage({required this.employeeId, super.key});

  final String employeeId;

  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    LeaveAccount account,
  ) async {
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
    return AppAsyncView<LeaveAccount>(
      value: ref.watch(leaveAccountProvider(employeeId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(leaveAccountProvider(employeeId)),
      builder: (BuildContext context, LeaveAccount data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.employeeLocation(employeeId)),
        title: l10n.homeLeaveBalance,
        subtitle: ref.watch(employeeFileProvider(employeeId)).value?.name,
        bottom: data.canAdjust && data.balances.isNotEmpty
            ? AppButton(
                label: l10n.leaveAdjust,
                isLoading: action.isLoading,
                onPressed: () => _adjust(context, ref, data),
              )
            : null,
        children: <Widget>[
          if (action.hasError && !action.isLoading) ...<Widget>[
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(action.error!, l10n),
            ),
            AppSpacing.gapMd,
          ],
          LeaveBalanceCards(account: data),
          LeaveMovements(account: data),
        ],
      ),
    );
  }
}
