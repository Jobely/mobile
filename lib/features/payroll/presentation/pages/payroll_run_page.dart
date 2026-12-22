import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

/// Écran 37 · Validation de la paie. Le paiement réel n'est jamais exécuté ici
/// sans validation par une personne autorisée (authentification renforcée).
class PayrollRunPage extends ConsumerWidget {
  const PayrollRunPage({super.key});

  String _step(BuildContext context, PayrollStepKind k) {
    final l10n = context.l10n;
    return switch (k) {
      PayrollStepKind.preparation => l10n.runStepPreparation,
      PayrollStepKind.calculation => l10n.runStepCalculation,
      PayrollStepKind.verification => l10n.runStepVerification,
      PayrollStepKind.validation => l10n.runStepValidation,
      PayrollStepKind.payment => l10n.runStepPayment,
    };
  }

  Future<void> _validate(
    BuildContext context,
    WidgetRef ref,
    PayrollRun run,
  ) async {
    final l10n = context.l10n;
    final bool confirmed = await AppDialog.confirm(
      context,
      title: l10n.runValidateTitle,
      message: l10n.runValidateMessage,
      confirmLabel: l10n.runValidate,
    );
    if (!confirmed) return;
    await ref.read(validatePayrollControllerProvider.notifier).validate(run.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<PayrollRun> run = ref.watch(payrollRunProvider);
    final AsyncValue<void> action = ref.watch(
      validatePayrollControllerProvider,
    );

    return AppAsyncView<PayrollRun>(
      value: run,
      onRetry: () => ref.invalidate(payrollRunProvider),
      builder: (BuildContext _, PayrollRun data) => AppTabPage(
        title: l10n.runTitle,
        subtitle: context.formatMonthYear(data.month),
        onRefresh: () => ref.refresh(payrollRunProvider.future),
        children: <Widget>[
          AppListCard(
            children: <Widget>[
              for (final PayrollStep s in data.steps)
                AppListRow(
                  title: _step(context, s.kind),
                  leading: Icon(
                    switch (s.state) {
                      PayrollStepState.done => Icons.check_circle_rounded,
                      PayrollStepState.current => Icons.timelapse_rounded,
                      PayrollStepState.upcoming =>
                        Icons.radio_button_unchecked_rounded,
                    },
                    color: switch (s.state) {
                      PayrollStepState.done => context.semanticColors.success,
                      PayrollStepState.current => context.colors.primary,
                      PayrollStepState.upcoming =>
                        context.colors.onSurfaceVariant,
                    },
                  ),
                ),
            ],
          ),
          AppSpacing.gapMd,
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(
                label: l10n.runPayslipsCalculated,
                value: '${data.payslipsCalculated}',
              ),
              AppSummaryEntry(
                label: l10n.runAnomalies,
                value: '${data.anomalies}',
              ),
            ],
          ),
          if (data.anomalies > 0) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(
              tone: AppTone.warning,
              message: l10n.runAnomaliesNotice(data.anomalies),
            ),
          ],
          if (action.hasError && !action.isLoading) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(action.error!, l10n),
            ),
          ],
          AppSpacing.gapXl,
          AppButton(
            label: l10n.runValidate,
            isLoading: action.isLoading,
            onPressed: data.canValidate
                ? () => _validate(context, ref, data)
                : null,
          ),
          AppSpacing.gapLg,
          AppFootnote(l10n.runNote),
        ],
      ),
    );
  }
}
