import 'package:jobely/features/notifications/domain/notification_models.dart';

abstract interface class NotificationRepository {
  Future<NotificationList> load({required bool unreadOnly, String? cursor});

  Future<int> countUnread();

  /// Renvoie le nombre de non lues restantes.
  Future<int> markAsRead(String id);

  /// Ce téléphone recevra les notifications de la session. `false` : le
  /// serveur n'envoie rien sur les téléphones.
  Future<bool> registerDevice(
    String installationId, {
    required bool ios,
    required String language,
  });

  /// Jusqu'à [lastId] compris : ce qui est arrivé depuis reste non lu.
  Future<int> markAllAsRead(String lastId);
}
