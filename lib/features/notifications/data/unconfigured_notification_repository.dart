import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';

class UnconfiguredNotificationRepository implements NotificationRepository {
  const UnconfiguredNotificationRepository();

  @override
  Future<List<AppNotification>> loadNotifications() => notConfigured();

  @override
  Future<void> markAsRead(String id) => notConfigured();
}
