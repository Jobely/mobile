import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_metric_card.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';

/// Un solde par type d'absence qui en a un.
class LeaveBalanceCards extends StatelessWidget {
  const LeaveBalanceCards({required this.account, super.key});

  final LeaveAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (account.balances.isEmpty) return AppFootnote(l10n.leaveNoBalance);
    return Column(
      children: <Widget>[
        for (final (int i, LeaveBalance b) in account.balances.indexed) ...[
          if (i > 0) AppSpacing.gapMd,
          AppMetricCard(
            label: b.name,
            value: context.formatDays(b.days),
            caption: _caption(context, b),
          ),
        ],
      ],
    );
  }
}

String? _caption(BuildContext context, LeaveBalance b) {
  final l10n = context.l10n;
  final String text = <String>[
    if (b.pendingDays > 0)
      l10n.leavePendingDays(context.formatDays(b.pendingDays)),
    if (b.daysPerMonth != null)
      l10n.leavePerMonth(context.formatDays(b.daysPerMonth!)),
  ].join(' · ');
  return text.isEmpty ? null : text;
}

/// Crédits, congés pris et corrections, avec leur auteur et leur motif.
class LeaveMovements extends StatelessWidget {
  const LeaveMovements({required this.account, super.key});

  final LeaveAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (account.movements.isEmpty) return const SizedBox.shrink();
    final bool several = account.balances.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSpacing.gapXl,
        AppSectionHeader(title: l10n.leaveMovements),
        AppListCard(
          children: <Widget>[
            for (final LeaveMovement m in account.movements)
              AppListRow(
                title: switch (m.type) {
                  LeaveMovementType.credit => l10n.leaveMoveCredit,
                  LeaveMovementType.taken => l10n.leaveMoveTaken,
                  LeaveMovementType.adjustment => l10n.leaveMoveAdjustment,
                  LeaveMovementType.carryOver => l10n.leaveMoveCarryOver,
                  LeaveMovementType.expiry => l10n.leaveMoveExpiry,
                  LeaveMovementType.reversal => l10n.leaveMoveReversal,
                  LeaveMovementType.departure => l10n.leaveMoveDeparture,
                },
                subtitle: <String>[
                  <String>[
                    if (several) m.typeName,
                    context.formatDate(m.date),
                    if (m.by != null) m.by!,
                  ].join(' · '),
                  if (m.reason != null) l10n.hoursQuote(m.reason!),
                ].join('\n'),
                trailing: Text(
                  context.formatDays(m.days, signed: true),
                  style: context.textStyles.titleSmall,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
