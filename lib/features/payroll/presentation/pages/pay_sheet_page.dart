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
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/pay_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_actions.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_documents.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_line_list.dart';
import 'package:jobely/features/payroll/presentation/widgets/pay_line_sheet.dart';
import 'package:jobely/features/payroll/presentation/widgets/payout_widgets.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// La paie d'une personne pour un mois : lignes calculées, modifiables tant que
/// la paie n'est pas validée.
class PaySheetPage extends ConsumerWidget {
  const PaySheetPage({
    required this.month,
    required this.employeeId,
    super.key,
  });

  final DateTime month;
  final String employeeId;

  PayKey get _key => (month: month, employeeId: employeeId);

  Future<void> _edit(BuildContext context, WidgetRef ref, PayLine line) async {
    final PayLineChoice? choice = await showPayLineSheet(context, line);
    if (choice == null) return;
    final PayrollController c = ref.read(payrollControllerProvider.notifier);
    final PayLineInput? input = choice.input;
    await (input == null
        ? c.clearLine(_key, line.key)
        : c.setLine(_key, line.key, input));
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    String currency,
  ) async {
    final PayExtraDraft? d = await showPayExtraSheet(context, currency);
    if (d == null) return;
    await ref
        .read(payrollControllerProvider.notifier)
        .addExtra(_key, kind: d.kind, label: d.label, amount: d.amount);
  }

  Future<void> _cancelPayout(
    BuildContext context,
    WidgetRef ref,
    Payout payout,
  ) async {
    final String? reason = await PayoutList.askReason(context);
    if (reason == null) return;
    final PayrollController c = ref.read(payrollControllerProvider.notifier);
    if (!await c.cancelPayout(_key, payout.id!, reason) && context.mounted) {
      AppFeedback.showError(context, c.failure!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(payrollControllerProvider);
    return AppAsyncView<PaySheet>(
      value: ref.watch(paySheetProvider(_key)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(paySheetProvider(_key)),
      builder: (BuildContext context, PaySheet data) {
        final PayItem item = data.item;
        final bool validated = item.status == PayStatus.validated;
        final bool editable = data.canEdit && !action.isLoading;
        final ValueChanged<PayLine>? onTap = editable
            ? (PayLine line) => _edit(context, ref, line)
            : null;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.payMonthPath),
          title: item.name,
          subtitle: context.formatMonthYear(data.month),
          bottom: item.canPay
              ? PayoutButton(month: data.month, items: <PayItem>[item])
              : validated || data.lines.isEmpty
              ? null
              : PayActions(
                  month: data.month,
                  items: <PayItem>[item],
                  fourEyes:
                      ref.watch(payrollSettingsProvider).value?.fourEyes ??
                      false,
                ),
          children: <Widget>[
            PayStatusBadge(item),
            AppSpacing.gapLg,
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
              AppSpacing.gapMd,
            ],
            if (!validated && !data.canEdit) ...<Widget>[
              AppBanner(message: l10n.payReadOnly),
              AppSpacing.gapMd,
            ],
            if (item.outdated) ...<Widget>[
              AppBanner(tone: AppTone.warning, message: l10n.payOutdated),
              AppSpacing.gapMd,
            ],
            for (final PayAlert a in item.alerts)
              if (a.kind != PayAlertKind.changedSince ||
                  data.gap == null) ...<Widget>[
                AppBanner(tone: AppTone.warning, message: a.label(context)),
                AppSpacing.gapMd,
              ],
            if (data.gap != null) ...<Widget>[
              AppBanner(
                tone: AppTone.warning,
                message: l10n.payGap(context.formatMoney(data.gap!)),
              ),
              AppSpacing.gapMd,
            ],
            if (data.lines.isEmpty)
              AppEmptyState(
                title: l10n.paySheetEmpty,
                message: l10n.paySheetEmptyHint,
              )
            else ...<Widget>[
              PayLineList(
                lines: <PayLine>[
                  for (final PayLine l in data.lines)
                    if (l.kind != PayLineKind.employerContribution) l,
                ],
                onTap: onTap,
              ),
              PayTotal(
                label: l10n.payTotal,
                value: context.formatMoney(item.total),
              ),
              if (data.employerTotal != null) ...<Widget>[
                AppSectionHeader(title: l10n.payEmployerTitle),
                AppFootnote.hint(
                  l10n.payEmployerHint(
                    context.formatMoney(data.employerTotal!),
                  ),
                ),
                AppSpacing.gapMd,
                PayLineList(
                  lines: <PayLine>[
                    for (final PayLine l in data.lines)
                      if (l.kind == PayLineKind.employerContribution) l,
                  ],
                  onTap: onTap,
                ),
                AppSpacing.gapXl,
              ],
            ],
            if (item.payment != null) ...<Widget>[
              PayoutList(
                payment: item.payment!,
                payouts: data.payouts,
                onCancel: action.isLoading
                    ? null
                    : (Payout p) => _cancelPayout(context, ref, p),
              ),
              if (ref.can(AppPermissions.payrollExport)) ...<Widget>[
                PayRecapButton(month: data.month, employeeId: employeeId),
                AppSpacing.gapSm,
              ],
            ],
            if (data.canEdit) ...<Widget>[
              AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.payExtraAdd,
                icon: Icons.add_rounded,
                onPressed: editable
                    ? () => _add(context, ref, data.currency)
                    : null,
              ),
              AppSpacing.gapSm,
            ],
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.paySheetCompensation,
              onPressed: () => context.push(
                AppRoutes.memberCompensationLocation(employeeId),
              ),
            ),
            AppSpacing.gapSm,
            if (data.preparedBy != null && !validated)
              AppFootnote.hint(
                l10n.payPreparedBy(
                  data.preparedBy!,
                  context.formatDate(data.preparedAt!),
                ),
              ),
            if (validated && data.validatedAt != null)
              AppFootnote.hint(
                l10n.payValidatedBy(
                  data.validatedBy ?? '',
                  context.formatDate(data.validatedAt!),
                ),
              ),
            if (validated) AppFootnote.hint(l10n.payValidatedNote),
          ],
        );
      },
    );
  }
}
