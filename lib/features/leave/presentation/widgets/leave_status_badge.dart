import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

class LeaveStatusBadge extends StatelessWidget {
  const LeaveStatusBadge({required this.request, super.key});

  final LeaveRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, AppTone tone) = switch (request.status) {
      LeaveStatus.pending => (l10n.leaveStatusPending, AppTone.warning),
      LeaveStatus.approved when request.declared => (
        l10n.leaveStatusDeclared,
        AppTone.success,
      ),
      LeaveStatus.approved => (l10n.leaveStatusApproved, AppTone.success),
      LeaveStatus.rejected => (l10n.leaveStatusRejected, AppTone.error),
      LeaveStatus.cancelled => (l10n.leaveStatusCancelled, AppTone.neutral),
      LeaveStatus.withdrawn => (l10n.leaveStatusWithdrawn, AppTone.neutral),
    };
    return AppBadge(label: label, tone: tone);
  }
}
