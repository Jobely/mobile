import 'package:jobely/features/notifications/domain/notification_models.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> loadNotifications();

  Future<void> markAsRead(String id);
}
