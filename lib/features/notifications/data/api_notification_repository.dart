import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';
import 'package:jobely/features/roles/domain/role_models.dart';

class ApiNotificationRepository implements NotificationRepository {
  const ApiNotificationRepository(this._api);

  final ApiClient _api;

  @override
  Future<NotificationList> load({
    required bool unreadOnly,
    String? cursor,
  }) async {
    final JsonMap json = await _api.get(
      '/notifications',
      query: <String, String>{
        if (unreadOnly) 'unread': 'true',
        'cursor': ?cursor,
      },
    );
    return NotificationList(
      unread: json['unread'] as int,
      items: <AppNotification>[
        for (final JsonMap n in (json['items'] as List<dynamic>).cast())
          _notification(n),
      ],
      nextCursor: json['nextCursor'] as String?,
    );
  }

  @override
  Future<int> countUnread() async =>
      _unread(await _api.get('/notifications/unread'));

  @override
  Future<int> markAsRead(String id) async =>
      _unread(await _api.post('/notifications/$id/read'));

  @override
  Future<bool> registerDevice(
    String installationId, {
    required bool ios,
    required String language,
  }) async {
    final JsonMap json = await _api.put(
      '/notifications/device',
      <String, dynamic>{
        'installationId': installationId,
        'platform': ios ? 'ios' : 'android',
        'locale': language,
      },
    );
    return json['enabled'] as bool;
  }

  @override
  Future<int> markAllAsRead(String lastId) async => _unread(
    await _api.post('/notifications/read-all', <String, dynamic>{
      'lastId': lastId,
    }),
  );

  static int _unread(JsonMap json) => json['unread'] as int;

  static AppNotification _notification(JsonMap n) {
    final JsonMap? person = n['person'] as JsonMap?;
    final JsonMap data = n['data'] as JsonMap;
    final List<dynamic> roles =
        data['roles'] as List<dynamic>? ?? const <dynamic>[];
    final String? month = data['month'] as String?;
    return AppNotification(
      id: n['id'] as String,
      kind: NotificationKind.fromCode(n['kind'] as String),
      createdAt: DateTime.parse(n['at'] as String).toLocal(),
      isUnread: !(n['read'] as bool),
      count: n['count'] as int,
      personId: person?['id'] as String?,
      personName: person == null
          ? null
          : '${person['firstName']} ${person['lastName']}',
      subjectId: n['subjectId'] as String?,
      date: _day(data['date']),
      month: month == null ? null : _day('$month-01'),
      start: _day(data['start']),
      end: _day(data['end']),
      roles: <AssignableRole>[
        for (final AssignableRole r in AssignableRole.values)
          if (roles.contains(r.code)) r,
      ],
    );
  }

  static DateTime? _day(Object? v) =>
      v == null ? null : DateTime.parse(v as String);
}
