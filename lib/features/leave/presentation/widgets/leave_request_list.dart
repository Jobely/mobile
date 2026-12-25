import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/leave_format.dart';
import 'package:jobely/features/leave/presentation/widgets/leave_status_badge.dart';

/// Absences cliquables. [showNames] : celles d'une équipe, déjà accordées.
class LeaveRequestList extends StatelessWidget {
  const LeaveRequestList({
    required this.requests,
    required this.emptyMessage,
    this.showNames = false,
    super.key,
  });

  final List<LeaveRequest> requests;
  final String emptyMessage;
  final bool showNames;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return AppBanner(message: emptyMessage);
    return AppListCard(
      children: <Widget>[
        for (final LeaveRequest r in requests)
          AppListRow(
            title: showNames ? r.employeeName : context.leaveTypeName(r),
            subtitle: <String>[
              if (showNames && r.typeLabel != null) r.typeLabel!,
              context.formatLeaveDates(r),
              context.formatDays(r.days),
            ].join(' · '),
            trailing: showNames ? null : LeaveStatusBadge(request: r),
            showChevron: true,
            onTap: () => context.push(AppRoutes.leaveRequestLocation(r.id)),
          ),
      ],
    );
  }
}
