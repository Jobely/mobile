import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

class LeaveStatusBadge extends StatelessWidget {
  const LeaveStatusBadge({required this.status, super.key});

  final LeaveStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, AppTone tone) = switch (status) {
      LeaveStatus.pending => (l10n.leaveStatusPending, AppTone.warning),
      LeaveStatus.approved => (l10n.leaveStatusApproved, AppTone.success),
      LeaveStatus.rejected => (l10n.leaveStatusRejected, AppTone.error),
      LeaveStatus.cancelled => (l10n.leaveStatusCancelled, AppTone.neutral),
    };
    return AppBadge(label: label, tone: tone);
  }
}
