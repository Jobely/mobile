import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';

/// Ce qui attend l'utilisateur ; chaque ligne ouvre la bonne page.
class AssistantTodoList extends StatelessWidget {
  const AssistantTodoList({required this.todo, super.key});

  final AssistantTodo todo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime? month = todo.monthToClose;
    final List<(String, VoidCallback)> rows = <(String, VoidCallback)>[
      if (todo.hoursToReview > 0)
        (
          l10n.teamPendingCount(todo.hoursToReview),
          () => context.go(AppRoutes.teamPath),
        ),
      if (todo.leaveToReview > 0)
        (
          l10n.homeLeaveToDecide(todo.leaveToReview),
          () => context.go(AppRoutes.teamLeavePath),
        ),
      if (todo.hoursToAnswer > 0)
        (
          l10n.assistantHoursToAnswer(todo.hoursToAnswer),
          () => context.go(AppRoutes.hoursPath),
        ),
      if (month != null)
        (
          l10n.assistantMonthToClose(context.formatMonthYear(month)),
          () => context.push(AppRoutes.monthClosingPath),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSectionHeader(title: l10n.homeTodoTitle),
        AppListCard(
          children: <Widget>[
            for (final (String title, VoidCallback open) in rows)
              AppListRow(title: title, showChevron: true, onTap: open),
          ],
        ),
      ],
    );
  }
}
