import 'package:jobely/features/notifications/domain/notification_models.dart';

abstract interface class NotificationRepository {
  Future<NotificationList> load({required bool unreadOnly, String? cursor});

  Future<int> countUnread();

  /// Renvoie le nombre de non lues restantes.
  Future<int> markAsRead(String id);

  /// Jusqu'à [lastId] compris : ce qui est arrivé depuis reste non lu.
  Future<int> markAllAsRead(String lastId);
}
