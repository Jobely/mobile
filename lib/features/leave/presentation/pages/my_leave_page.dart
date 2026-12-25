import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_account_view.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_request_list.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Écran 26 · Mes congés.
class MyLeavePage extends ConsumerWidget {
  const MyLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<LeaveAccount>(
      value: ref.watch(leaveAccountProvider(null)),
      onRetry: () => ref.invalidate(leaveAccountProvider(null)),
      builder: (BuildContext _, LeaveAccount account) =>
          AppAsyncView<List<LeaveRequest>>(
            value: ref.watch(leaveRequestsProvider(null)),
            onRetry: () => ref.invalidate(leaveRequestsProvider(null)),
            builder: (BuildContext _, List<LeaveRequest> requests) =>
                AppTabPage(
                  title: l10n.leaveTitle,
                  onRefresh: () {
                    ref.invalidate(leaveRequestsProvider(null));
                    return ref.refresh(leaveAccountProvider(null).future);
                  },
                  children: <Widget>[
                    LeaveBalanceCards(account: account),
                    if (ref.can(AppPermissions.leaveRequest)) ...<Widget>[
                      AppSpacing.gapMd,
                      AppButton(
                        label: l10n.leaveRequestTitle,
                        icon: Icons.add_rounded,
                        onPressed: () =>
                            context.push(AppRoutes.requestLeavePath),
                      ),
                    ],
                    AppSpacing.gapXl,
                    AppSectionHeader(title: l10n.leaveMyRequests),
                    LeaveRequestList(
                      requests: requests,
                      emptyMessage: l10n.leaveNoRequests,
                    ),
                    LeaveMovements(account: account),
                  ],
                ),
          ),
    );
  }
}
