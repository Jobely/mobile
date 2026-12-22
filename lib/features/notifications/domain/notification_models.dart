enum NotificationCategory { hours, leave, payroll, team, security }

/// Les notifications n'affichent jamais de montants de salaire.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isUnread,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isUnread;
}
