import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/leave_format.dart';
import 'package:jobely/features/leave/presentation/pages/leave_request_page.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_advice_view.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_request_list.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Écran 31 · Congés de l'équipe : demandes à traiter et absences à venir.
class TeamLeavePage extends ConsumerWidget {
  const TeamLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // L'action échoue ici si la demande vient d'être traitée ailleurs.
    ref.listen(leaveControllerProvider, (_, AsyncValue<void> next) {
      if (next.hasError && !next.isLoading) {
        AppFeedback.showError(context, next.error!);
      }
    });

    return AppAsyncView<List<LeaveRequest>>(
      value: ref.watch(leaveToDecideProvider),
      onRetry: () => ref.invalidate(leaveToDecideProvider),
      builder: (BuildContext _, List<LeaveRequest> data) => AppTabPage(
        title: l10n.teamLeaveTitle,
        onRefresh: () {
          ref.invalidate(teamAbsencesProvider);
          return ref.refresh(leaveToDecideProvider.future);
        },
        children: <Widget>[
          if (ref.can(AppPermissions.leaveRequest)) ...<Widget>[
            AppListCard(
              children: <Widget>[
                AppListRow(
                  title: l10n.leaveTitle,
                  leading: const AppIconBadge(
                    icon: Icons.beach_access_outlined,
                  ),
                  showChevron: true,
                  onTap: () => context.go(AppRoutes.leavePath),
                ),
              ],
            ),
            AppSpacing.gapXl,
          ],
          AppSectionHeader(title: l10n.teamLeavePending(data.length)),
          for (final LeaveRequest r in data) ...<Widget>[
            _RequestCard(request: r),
            AppSpacing.gapMd,
          ],
          AppSpacing.gapLg,
          AppSectionHeader(title: l10n.leaveTeamAbsences),
          ...ref
              .watch(teamAbsencesProvider)
              .when(
                loading: () => const <Widget>[AppLoader()],
                error: (Object e, StackTrace _) => <Widget>[
                  AppBanner(
                    tone: AppTone.error,
                    message: errorMessage(e, l10n),
                  ),
                ],
                data: (List<LeaveRequest> absences) => <Widget>[
                  LeaveRequestList(
                    requests: absences,
                    emptyMessage: l10n.leaveNoAbsence,
                    showNames: true,
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request});

  final LeaveRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final LeaveRequest r = request;
    final bool busy = ref.watch(leaveControllerProvider).isLoading;
    final LeaveController controller = ref.read(
      leaveControllerProvider.notifier,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () => context.push(AppRoutes.leaveRequestLocation(r.id)),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        r.employeeName,
                        style: context.textStyles.titleMedium,
                      ),
                      Text(
                        <String>[
                          if (r.typeLabel != null) r.typeLabel!,
                          context.formatLeaveDates(r),
                          context.formatDays(r.days),
                        ].join(' · '),
                        style: context.textStyles.labelLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (r.comment != null) ...<Widget>[
                        AppSpacing.gapXs,
                        Text(
                          l10n.hoursQuote(r.comment!),
                          style: context.textStyles.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (r.advice != null) LeaveAdviceView(advice: r.advice!),
          AppSpacing.gapLg,
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.secondary,
                  label: l10n.leaveRefuse,
                  onPressed: busy
                      ? null
                      : () => rejectLeave(context, controller, r.id),
                ),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: AppButton(
                  label: l10n.leaveApprove,
                  onPressed: busy ? null : () => controller.approve(r.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
