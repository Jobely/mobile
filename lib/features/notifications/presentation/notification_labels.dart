import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';

extension NotificationLabels on AppNotification {
  IconData get icon => switch (kind?.category) {
    NotificationCategory.hours => Icons.schedule_outlined,
    NotificationCategory.leave => Icons.beach_access_outlined,
    NotificationCategory.payroll => Icons.payments_outlined,
    NotificationCategory.team => Icons.groups_outlined,
    null => Icons.notifications_none_rounded,
  };

  String title(BuildContext context) {
    final l10n = context.l10n;
    return switch (kind) {
      NotificationKind.hoursToReview => l10n.notifHoursToReview,
      NotificationKind.hoursDisputed => l10n.notifHoursDisputed,
      NotificationKind.hoursCorrectionRequested => l10n.notifHoursCorrection,
      NotificationKind.hoursEnteredForYou => l10n.notifHoursEntered,
      NotificationKind.hoursChangedForYou => l10n.notifHoursChanged,
      NotificationKind.leaveRequested => l10n.notifLeaveRequested,
      NotificationKind.leaveDeclared => l10n.notifLeaveDeclared,
      NotificationKind.leaveWithdrawn => l10n.notifLeaveWithdrawn,
      NotificationKind.leaveApproved => l10n.notifLeaveApproved,
      NotificationKind.leaveRejected => l10n.notifLeaveRejected,
      NotificationKind.leaveCancelled => l10n.notifLeaveCancelled,
      NotificationKind.leaveEnteredForYou => l10n.notifLeaveEntered,
      NotificationKind.payPrepared => l10n.notifPayPrepared,
      NotificationKind.payValidated => l10n.notifPayValidated,
      NotificationKind.payPayout => l10n.notifPayPayout,
      NotificationKind.managerChanged => l10n.notifManagerChanged,
      NotificationKind.memberAssigned => l10n.notifMemberAssigned,
      NotificationKind.roleGranted => l10n.notifRoleGranted,
      NotificationKind.invitationAccepted => l10n.notifInvitationAccepted,
      null => l10n.notifUnknown,
    };
  }

  /// « Kossi Mensah · 3 déclarations », « 4 – 8 janv. »…
  String body(BuildContext context) {
    final l10n = context.l10n;
    if (kind == null) return l10n.notifUnknownBody;
    final bool grouped =
        count > 1 && kind!.category == NotificationCategory.hours;
    return <String>[
      ?personName,
      if (grouped) l10n.notifHoursCount(count),
      // Regroupées : la date ne serait que celle de la dernière.
      if (date != null && !grouped) context.formatWeekdayDayMonth(date!),
      if (month != null) context.formatMonthYear(month!),
      if (start != null && end != null)
        start == end
            ? context.formatWeekdayDayMonth(start!)
            : context.formatDateRange(start!, end!),
      for (final AssignableRole r in roles) r.label(l10n),
    ].join(' · ');
  }
}
