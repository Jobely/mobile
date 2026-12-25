enum HomeTodoKind { hoursDispute, payslip, leaveRequest, other }

class HomeTodo {
  const HomeTodo({
    required this.title,
    required this.subtitle,
    required this.kind,
    this.targetId,
  });

  final String title;
  final String subtitle;
  final HomeTodoKind kind;
  final String? targetId;
}

class HomeOverview {
  const HomeOverview({
    required this.todos,
    required this.todayMinutes,
    required this.weekMinutes,
    required this.weekExpectedMinutes,
    required this.pendingDays,
    this.leaveBalanceDays,
  });

  final List<HomeTodo> todos;
  final int todayMinutes;
  final int weekMinutes;
  final int weekExpectedMinutes;
  final int pendingDays;
  final int? leaveBalanceDays;
}
