import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';
import 'package:jobely/features/notifications/domain/reminder_settings.dart';

class UnconfiguredNotificationRepository implements NotificationRepository {
  const UnconfiguredNotificationRepository();

  @override
  Future<NotificationList> load({required bool unreadOnly, String? cursor}) =>
      notConfigured();

  @override
  Future<int> countUnread() => notConfigured();

  @override
  Future<int> markAsRead(String id) => notConfigured();

  @override
  Future<bool> registerDevice(
    String installationId, {
    required bool ios,
    required String language,
  }) => notConfigured();

  @override
  Future<int> markAllAsRead(String lastId) => notConfigured();

  @override
  Future<Set<NotificationCategory>> loadPreferences() => notConfigured();

  @override
  Future<Set<NotificationCategory>> savePreferences(
    Set<NotificationCategory> ringing,
  ) => notConfigured();

  @override
  Future<ReminderSettings> loadReminders() => notConfigured();

  @override
  Future<void> saveReminders(ReminderSettings settings) => notConfigured();
}
