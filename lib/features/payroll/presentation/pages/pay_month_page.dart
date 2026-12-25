import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_month_picker.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_actions.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_documents.dart';
import 'package:jobely/features/payroll/presentation/widgets/payout_widgets.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Paie du mois : ce que chacun doit recevoir, ce qui reste à vérifier,
/// validation. Jobely ne verse rien.
class PayMonthPage extends ConsumerStatefulWidget {
  const PayMonthPage({this.month, super.key});

  /// Mois à ouvrir (par défaut : le mois précédent).
  final DateTime? month;

  @override
  ConsumerState<PayMonthPage> createState() => _PayMonthPageState();
}

class _PayMonthPageState extends ConsumerState<PayMonthPage> {
  @override
  void initState() {
    super.initState();
    final DateTime? month = widget.month;
    if (month == null) return;
    // Un fournisseur ne se modifie pas pendant la construction de l'écran.
    Future<void>.microtask(() {
      if (mounted) ref.read(payMonthCursorProvider.notifier).show(month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(payrollControllerProvider);
    final MonthCursor cursor = ref.read(payMonthCursorProvider.notifier);
    return AppAsyncView<PayMonth>(
      value: ref.watch(payMonthProvider),
      onRetry: () => ref.invalidate(payMonthProvider),
      builder: (BuildContext context, PayMonth data) {
        final bool validated = data.items.any(
          (PayItem i) => i.status == PayStatus.validated,
        );
        return AppTabPage(
          title: l10n.payMonthTitle,
          onRefresh: () => ref.refresh(payMonthProvider.future),
          actions: <Widget>[
            IconButton(
              tooltip: l10n.paySettingsTitle,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.push(AppRoutes.payrollSettingsPath),
            ),
          ],
          children: <Widget>[
            AppMonthPicker(
              month: ref.watch(payMonthCursorProvider),
              onPrevious: cursor.previous,
              onNext: cursor.next,
            ),
            AppSpacing.gapLg,
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
              AppSpacing.gapMd,
            ],
            if (data.monthNotEnded) ...<Widget>[
              AppBanner(message: l10n.payMonthNotEnded),
              AppSpacing.gapMd,
            ],
            if (data.hoursNotClosed) ...<Widget>[
              AppBanner(tone: AppTone.warning, message: l10n.payHoursNotClosed),
              AppSpacing.gapMd,
            ],
            if (data.items.isEmpty)
              SizedBox(
                height: 240,
                child: AppEmptyState(
                  title: l10n.payMonthEmpty,
                  message: l10n.payMonthEmptyHint,
                ),
              )
            else ...<Widget>[
              AppSummaryCard(
                entries: <AppSummaryEntry>[
                  AppSummaryEntry(
                    label: l10n.payMonthTotal,
                    value: context.formatMoney(data.total),
                  ),
                  AppSummaryEntry(
                    label: l10n.payMonthValidated,
                    value: l10n.payMonthProgress(
                      data.items
                          .where((PayItem i) => i.status == PayStatus.validated)
                          .length,
                      data.items.length,
                    ),
                  ),
                  if (validated) ...<AppSummaryEntry>[
                    if (data.paid != null)
                      AppSummaryEntry(
                        label: l10n.payMonthPaid,
                        value: context.formatMoney(data.paid!),
                      ),
                    if (data.remaining != null)
                      AppSummaryEntry(
                        label: l10n.payMonthRemaining,
                        value: context.formatMoney(data.remaining!),
                      ),
                  ],
                ],
              ),
              PayActions(
                month: data.month,
                items: data.items,
                fourEyes: data.fourEyes,
                wholeMonth: true,
              ),
              if (data.items.any((PayItem i) => i.canPay)) ...<Widget>[
                AppSpacing.gapLg,
                PayoutButton(month: data.month, items: data.items),
              ],
              AppSpacing.gapXl,
              AppListCard(
                children: <Widget>[
                  for (final PayItem i in data.items)
                    AppListRow(
                      title: i.name,
                      subtitle: <String>[
                        context.formatMoney(i.total),
                        for (final PayAlert a in i.alerts) a.label(context),
                      ].join('\n'),
                      trailing: PayStatusBadge(i),
                      showChevron: true,
                      onTap: () => context.push(
                        AppRoutes.paySheetLocation(data.month, i.employeeId),
                      ),
                    ),
                ],
              ),
            ],
            if (data.contributions.isNotEmpty) ...<Widget>[
              AppSpacing.gapXl,
              AppSectionHeader(title: l10n.payContributionsDue),
              AppFootnote.hint(l10n.payContributionsDueHint),
              AppSpacing.gapMd,
              AppListCard(
                children: <Widget>[
                  for (final ContributionTotal c in data.contributions)
                    AppListRow(
                      title: c.name ?? l10n.payContributionsAdjusted,
                      subtitle: <String>[
                        if (c.employee.minorUnits != 0)
                          l10n.payContributionsWithheld(
                            context.formatMoney(c.employee),
                          ),
                        if (c.employer.minorUnits != 0)
                          l10n.contributionEmployer(
                            context.formatMoney(c.employer),
                          ),
                      ].join('\n'),
                      trailing: Text(
                        context.formatMoney(c.total),
                        style: context.textStyles.titleSmall,
                      ),
                    ),
                ],
              ),
            ],
            if (data.others.isNotEmpty) ...<Widget>[
              AppSpacing.gapXl,
              AppSectionHeader(title: l10n.payMonthOthers),
              AppFootnote.hint(l10n.payMonthOthersHint),
              AppSpacing.gapMd,
              AppListCard(
                children: <Widget>[
                  for (final ({String id, String name}) p in data.others)
                    AppListRow(
                      title: p.name,
                      showChevron: true,
                      onTap: () => context.push(
                        AppRoutes.paySheetLocation(data.month, p.id),
                      ),
                    ),
                ],
              ),
            ],
            AppSpacing.gapXl,
            AppListCard(
              children: <Widget>[
                if (validated && ref.can(AppPermissions.payrollExport))
                  PayExportRow(month: data.month),
                AppListRow(
                  title: l10n.compensationsTitle,
                  leading: const AppIconBadge(icon: Icons.payments_outlined),
                  showChevron: true,
                  onTap: () => context.go(AppRoutes.compensationsPath),
                ),
                AppListRow(
                  title: l10n.contributionsTitle,
                  leading: const AppIconBadge(icon: Icons.percent_rounded),
                  showChevron: true,
                  onTap: () => context.push(AppRoutes.contributionsPath),
                ),
              ],
            ),
            AppSpacing.gapLg,
            AppFootnote(l10n.compensationNote),
          ],
        );
      },
    );
  }
}
