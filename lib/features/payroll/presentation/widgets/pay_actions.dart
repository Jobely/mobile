import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// « Valider » et, si une autre personne doit valider, « Signaler comme prêtes ».
/// Porte sur une paie, ou sur toutes celles du mois ([wholeMonth]).
class PayActions extends ConsumerWidget {
  const PayActions({
    required this.month,
    required this.items,
    required this.fourEyes,
    this.wholeMonth = false,
    super.key,
  });

  final DateTime month;
  final List<PayItem> items;
  final bool fourEyes;
  final bool wholeMonth;

  Future<void> _validate(
    BuildContext context,
    WidgetRef ref,
    List<PayItem> ready,
  ) async {
    final l10n = context.l10n;
    final bool ok = await AppDialog.confirm(
      context,
      title: ready.length == 1
          ? l10n.payValidateOneTitle(ready.single.name)
          : l10n.payValidateTitle(ready.length),
      message: l10n.payValidateMessage(
        context.formatMoney(_sum(ready)),
        context.formatMonthYear(month),
      ),
      confirmLabel: l10n.payValidateConfirm,
    );
    if (!ok || !context.mounted) return;
    final PayrollController controller = ref.read(
      payrollControllerProvider.notifier,
    );
    await runWithPassword(
      context,
      action: () => controller.validate(month, ready),
      failure: () => controller.failure,
    );
  }

  static Money _sum(List<PayItem> items) => Money(
    minorUnits: items.fold(0, (int s, PayItem i) => s + i.total.minorUnits),
    currency: items.first.total.currency,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bool loading = ref.watch(payrollControllerProvider).isLoading;
    final List<PayItem> ready = <PayItem>[
      for (final PayItem i in items)
        if (i.canValidate) i,
    ];
    final bool prepares =
        ref.can(AppPermissions.compensationConfigure) &&
        (fourEyes || !ref.can(AppPermissions.payrollValidate));
    final List<PayItem> toPrepare = <PayItem>[
      if (prepares)
        for (final PayItem i in items)
          if (i.canPrepare) i,
    ];
    final bool waiting =
        prepares &&
        items.any(
          (PayItem i) =>
              i.status == PayStatus.prepared &&
              !i.outdated &&
              !i.blocked &&
              !i.canValidate,
        );
    if (!waiting && ready.isEmpty && toPrepare.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (wholeMonth) AppSpacing.gapLg,
        if (waiting) ...<Widget>[
          AppBanner(message: l10n.payWaitingOther),
          if (ready.isNotEmpty || toPrepare.isNotEmpty) AppSpacing.gapMd,
        ],
        if (ready.isNotEmpty)
          AppButton(
            label: wholeMonth
                ? l10n.payValidate(ready.length)
                : l10n.payValidateThis,
            isLoading: loading,
            onPressed: () => _validate(context, ref, ready),
          ),
        if (ready.isNotEmpty && toPrepare.isNotEmpty) AppSpacing.gapSm,
        if (toPrepare.isNotEmpty)
          AppButton(
            variant: ready.isEmpty
                ? AppButtonVariant.primary
                : AppButtonVariant.secondary,
            label: wholeMonth
                ? l10n.payPrepare(toPrepare.length)
                : l10n.payPrepareThis,
            isLoading: loading,
            onPressed: () => ref
                .read(payrollControllerProvider.notifier)
                .prepare(month, toPrepare),
          ),
      ],
    );
  }
}
