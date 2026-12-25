import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_documents.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_line_list.dart';
import 'package:jobely/features/payroll/presentation/widgets/payout_widgets.dart';

/// Écran 27 · Ma paie : ses paies validées, et une estimation si l'entreprise
/// l'autorise.
class PayrollPage extends ConsumerWidget {
  const PayrollPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<OwnPays>(
      value: ref.watch(ownPaysProvider),
      onRetry: () => ref.invalidate(ownPaysProvider),
      builder: (BuildContext context, OwnPays data) {
        final OwnPay? estimate = data.estimate;
        return AppTabPage(
          title: l10n.payTitle,
          onRefresh: () => ref.refresh(ownPaysProvider.future),
          children: <Widget>[
            if (estimate != null) ...<Widget>[
              AppSectionHeader(title: context.formatMonthYear(estimate.month)),
              PayLineList(lines: estimate.lines),
              PayTotal(
                label: l10n.payEstimate,
                value: context.formatMoney(estimate.total),
              ),
              AppFootnote.hint(l10n.payEstimateCaption),
              AppSpacing.gapXl,
            ],
            if (data.items.isNotEmpty) ...<Widget>[
              AppSectionHeader(title: l10n.payHistory),
              AppListCard(
                children: <Widget>[
                  for (final OwnPay p in data.items)
                    AppListRow(
                      title: context.formatMonthYear(p.month),
                      // « À payer » serait trompeur si l'entreprise ne note
                      // pas ses versements.
                      subtitle: switch (p.payment?.status) {
                        null || PaymentStatus.pending => null,
                        final PaymentStatus s => s.badge(l10n).$1,
                      },
                      trailing: Text(
                        context.formatMoney(p.total),
                        style: context.textStyles.titleSmall,
                      ),
                      showChevron: true,
                      onTap: () =>
                          context.push(AppRoutes.ownPayLocation(p.month)),
                    ),
                ],
              ),
            ] else if (estimate == null)
              SizedBox(
                height: 240,
                child: AppEmptyState(
                  title: l10n.payOwnEmpty,
                  message: l10n.payOwnEmptyHint,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Une de ses paies validées.
class OwnPayPage extends ConsumerWidget {
  const OwnPayPage({required this.month, super.key});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<OwnPay>(
      value: ref.watch(ownPayProvider(month)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(ownPayProvider(month)),
      builder: (BuildContext context, OwnPay data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.payrollPath),
        title: context.formatMonthYear(data.month),
        subtitle: l10n.payRecap,
        children: <Widget>[
          PayLineList(lines: data.lines),
          PayTotal(
            label: l10n.payOwnTotal,
            value: context.formatMoney(data.total),
          ),
          if (data.payment != null)
            PayoutList(payment: data.payment!, payouts: data.payouts),
          PayRecapButton(month: data.month),
          AppSpacing.gapMd,
          if (data.validatedAt != null)
            AppFootnote(
              l10n.payOwnValidatedOn(context.formatDate(data.validatedAt!)),
            ),
        ],
      ),
    );
  }
}
