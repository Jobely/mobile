import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/document_sharer.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

typedef _Load = Future<SharedDocument> Function(
  PayrollRepository repository,
  String lang,
);

/// Demande le document au serveur, puis ouvre la feuille de partage.
Future<void> _shareDocument(
  BuildContext context,
  WidgetRef ref,
  _Load load,
) async {
  final PayDocumentController controller = ref.read(
    payDocumentControllerProvider.notifier,
  );
  final ShareDocument share = ref.read(shareDocumentProvider);
  final String lang = context.l10n.localeName;
  final RenderObject? box = context.findRenderObject();
  final Rect? origin = box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  SharedDocument? document;
  final bool ok = await runWithPassword(
    context,
    action: () async {
      document = await controller.load((PayrollRepository r) => load(r, lang));
      return document != null;
    },
    failure: () => controller.failure,
  );
  if (!ok) {
    final Object? error = controller.failure;
    if (error != null && context.mounted) {
      AppFeedback.showError(context, error);
    }
    return;
  }
  try {
    await share(document!, origin);
  } on Exception catch (e) {
    if (context.mounted) AppFeedback.showError(context, e);
  }
}

/// Récapitulatif PDF d'une paie validée ; [employeeId] à `null` : la sienne.
class PayRecapButton extends ConsumerWidget {
  const PayRecapButton({required this.month, this.employeeId, super.key});

  final DateTime month;
  final String? employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppButton(
    variant: AppButtonVariant.secondary,
    icon: Icons.picture_as_pdf_outlined,
    label: context.l10n.payRecapShare,
    isLoading: ref.watch(payDocumentControllerProvider).isLoading,
    onPressed: () => _shareDocument(
      context,
      ref,
      (PayrollRepository r, String lang) => employeeId == null
          ? r.ownRecap(month, lang)
          : r.recap(month, employeeId!, lang),
    ),
  );
}

/// « Exporter pour le comptable » : choix du fichier, puis partage.
class PayExportRow extends ConsumerWidget {
  const PayExportRow({required this.month, super.key});

  final DateTime month;

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final PayExport? content = await showModalBottomSheet<PayExport>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _ExportChoice(),
    );
    if (content == null || !context.mounted) return;
    await _shareDocument(
      context,
      ref,
      (PayrollRepository r, String lang) => r.export(month, content, lang),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool loading = ref.watch(payDocumentControllerProvider).isLoading;
    return AppListRow(
      title: context.l10n.payExport,
      leading: const AppIconBadge(icon: Icons.table_view_outlined),
      showChevron: true,
      onTap: loading ? null : () => _export(context, ref),
    );
  }
}

class _ExportChoice extends StatelessWidget {
  const _ExportChoice();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.payExport, style: context.textStyles.titleLarge),
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.payExportHint),
          AppSpacing.gapLg,
          AppListCard(
            children: <Widget>[
              AppListRow(
                title: l10n.payExportPays,
                subtitle: l10n.payExportPaysHint,
                showChevron: true,
                onTap: () => Navigator.of(context).pop(PayExport.pays),
              ),
              AppListRow(
                title: l10n.payoutsTitle,
                subtitle: l10n.payExportPayoutsHint,
                showChevron: true,
                onTap: () => Navigator.of(context).pop(PayExport.payouts),
              ),
            ],
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
