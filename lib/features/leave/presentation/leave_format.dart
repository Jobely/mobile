import 'package:flutter/widgets.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

extension LeaveFormat on BuildContext {
  /// « lun. 4 janv. · matin » ou « 4 – 8 janv. ».
  String formatLeaveDates(LeaveRequest r) {
    if (r.start != r.end) return formatDateRange(r.start, r.end);
    return <String>[
      formatWeekdayDayMonthShort(r.start),
      if (r.endHalf) l10n.leaveMorning,
      if (r.startHalf) l10n.leaveAfternoon,
    ].join(' · ');
  }

  /// Type d'absence, ou « Absence » s'il est confidentiel.
  String leaveTypeName(LeaveRequest r) => r.typeLabel ?? l10n.leaveTypeHidden;
}
