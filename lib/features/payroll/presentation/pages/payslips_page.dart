import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

/// Écran 28 · Mes bulletins de paie. Chaque téléchargement est journalisé par le serveur.
class PayslipsPage extends ConsumerWidget {
  const PayslipsPage({super.key});

  Future<void> _download(BuildContext context, WidgetRef ref, Payslip p) async {
    final Uri? uri = await ref
        .read(payslipDownloadControllerProvider.notifier)
        .request(p.id);
    if (!context.mounted) return;
    if (uri == null) {
      AppFeedback.showError(
        context,
        ref.read(payslipDownloadControllerProvider).error!,
      );
    } else {
      // L'ouverture / l'enregistrement du fichier sera branché avec le plugin
      // de partage de fichiers au moment de l'intégration de l'API.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.payslipReady)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<List<Payslip>> items = ref.watch(payslipsProvider);

    return AppAsyncView<List<Payslip>>(
      value: items,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(payslipsProvider),
      builder: (BuildContext _, List<Payslip> data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.payrollPath),
        title: l10n.payslipsTitle,
        children: <Widget>[
          if (data.isEmpty)
            SizedBox(
              height: 280,
              child: AppEmptyState(
                emoji: '📄',
                title: l10n.payslipsEmptyTitle,
                message: l10n.payslipsEmptyMessage,
              ),
            )
          else
            AppListCard(
              children: <Widget>[
                for (final Payslip p in data)
                  AppListRow(
                    title: context.formatMonthYear(p.month),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppBadge(
                          label: switch (p.status) {
                            PayslipStatus.available => l10n.payslipAvailable,
                            PayslipStatus.inValidation =>
                              l10n.payslipInValidation,
                            PayslipStatus.upcoming => l10n.payslipUpcoming,
                          },
                          tone: switch (p.status) {
                            PayslipStatus.available => AppTone.success,
                            PayslipStatus.inValidation => AppTone.warning,
                            PayslipStatus.upcoming => AppTone.neutral,
                          },
                        ),
                        if (p.status == PayslipStatus.available)
                          IconButton(
                            tooltip: l10n.payslipDownload,
                            icon: const Icon(Icons.download_rounded),
                            onPressed: () => _download(context, ref, p),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          AppSpacing.gapLg,
          AppFootnote(l10n.payslipsLoggedNote),
        ],
      ),
    );
  }
}
