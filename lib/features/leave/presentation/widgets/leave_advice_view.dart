import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

/// Avertissements avant de décider : collègues absents, solde, heures.
class LeaveAdviceView extends StatelessWidget {
  const LeaveAdviceView({required this.advice, super.key});

  final LeaveAdvice advice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int more = advice.absentCount - advice.absent.length;
    final List<String> messages = <String>[
      if (advice.absentCount > 0)
        <String>[
          l10n.leaveAdviceAbsent(advice.absentCount),
          for (final TeamAbsence a in advice.absent)
            <String>[
              '• ${a.name}',
              a.start == a.end
                  ? context.formatDayMonth(a.start)
                  : context.formatDateRange(a.start, a.end),
              if (a.pending) l10n.leaveAdvicePending,
            ].join(' · '),
          if (more > 0) l10n.leaveAdviceMore(more),
        ].join('\n'),
      if (advice.balanceInsufficient) l10n.leaveIssueBalance,
      if (advice.hoursDeclared) l10n.leaveIssueHours,
      if (advice.monthClosed) l10n.leaveIssueMonthClosed,
    ];
    return Column(
      children: <Widget>[
        for (final String m in messages) ...<Widget>[
          AppSpacing.gapMd,
          AppBanner(tone: AppTone.warning, message: m),
        ],
      ],
    );
  }
}
