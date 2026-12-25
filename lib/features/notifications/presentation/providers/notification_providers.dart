import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/notifications/data/unconfigured_notification_repository.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';
import 'package:jobely/features/notifications/domain/reminder_settings.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>(
      (Ref ref) => const UnconfiguredNotificationRepository(),
    );

/// Pastille de la cloche ; relue au retour dans l'application.
final FutureProvider<int> unreadNotificationsProvider =
    FutureProvider.autoDispose<int>((Ref ref) {
      final AppLifecycleListener listener = AppLifecycleListener(
        onResume: ref.invalidateSelf,
      );
      ref.onDispose(listener.dispose);
      return ref.read(notificationRepositoryProvider).countUnread();
    }, retry: noRetry);

/// Filtre « Non lues ».
class UnreadOnly extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final NotifierProvider<UnreadOnly, bool> unreadOnlyProvider =
    NotifierProvider.autoDispose<UnreadOnly, bool>(UnreadOnly.new);

class NotificationListController extends AsyncNotifier<NotificationList> {
  NotificationRepository get _repository =>
      ref.read(notificationRepositoryProvider);

  bool _loadingMore = false;

  @override
  Future<NotificationList> build() {
    _loadingMore = false;
    // Une notification du téléphone ramène souvent à une liste déjà ouverte.
    final AppLifecycleListener listener = AppLifecycleListener(
      onResume: ref.invalidateSelf,
    );
    ref.onDispose(listener.dispose);
    return _repository.load(unreadOnly: ref.watch(unreadOnlyProvider));
  }

  Future<void> loadMore() async {
    final NotificationList? before = state.value;
    if (before?.nextCursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final bool unreadOnly = ref.read(unreadOnlyProvider);
      final NotificationList next = await _repository.load(
        unreadOnly: unreadOnly,
        cursor: before!.nextCursor,
      );
      final NotificationList? now = ref.mounted ? state.value : null;
      // Liste rechargée entre-temps : cette suite n'est plus la sienne.
      if (now == null || now.nextCursor != before.nextCursor) return;
      final Set<String> known = <String>{
        for (final AppNotification n in now.items) n.id,
      };
      state = AsyncData<NotificationList>(
        NotificationList(
          unread: next.unread,
          items: <AppNotification>[
            ...now.items,
            for (final AppNotification n in next.items)
              if (!known.contains(n.id)) n,
          ],
          nextCursor: next.nextCursor,
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> markAsRead(String id) async {
    final int unread = await _repository.markAsRead(id);
    final NotificationList? now = ref.mounted ? state.value : null;
    if (now == null) return;
    state = AsyncData<NotificationList>(
      NotificationList(
        unread: unread,
        items: <AppNotification>[
          for (final AppNotification n in now.items)
            n.id == id ? n.asRead() : n,
        ],
        nextCursor: now.nextCursor,
      ),
    );
  }

  Future<void> markAllAsRead() async {
    final List<AppNotification> items =
        state.value?.items ?? const <AppNotification>[];
    if (items.isEmpty) return;
    await _repository.markAllAsRead(items.first.id);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final AsyncNotifierProvider<NotificationListController, NotificationList>
notificationsProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationListController,
      NotificationList
    >(NotificationListController.new, retry: noRetry);

/// Catégories qui font sonner ses téléphones.
class RingingController extends AsyncNotifier<Set<NotificationCategory>> {
  NotificationRepository get _repository =>
      ref.read(notificationRepositoryProvider);

  @override
  Future<Set<NotificationCategory>> build() => _repository.loadPreferences();

  /// L'interrupteur suit le doigt ; il revient en arrière en cas d'échec.
  Future<void> setRinging(NotificationCategory category, bool value) async {
    final Set<NotificationCategory> before = state.requireValue;
    final Set<NotificationCategory> wanted = <NotificationCategory>{
      ...before,
      if (value) category,
    }..removeWhere((NotificationCategory c) => c == category && !value);
    state = AsyncData<Set<NotificationCategory>>(wanted);
    try {
      final Set<NotificationCategory> saved = await _repository.savePreferences(
        wanted,
      );
      if (ref.mounted) state = AsyncData<Set<NotificationCategory>>(saved);
    } on Object {
      if (ref.mounted) state = AsyncData<Set<NotificationCategory>>(before);
      rethrow;
    }
  }
}

final AsyncNotifierProvider<RingingController, Set<NotificationCategory>>
ringingProvider =
    AsyncNotifierProvider.autoDispose<
      RingingController,
      Set<NotificationCategory>
    >(RingingController.new, retry: noRetry);

final FutureProvider<ReminderSettings> reminderSettingsProvider =
    FutureProvider.autoDispose<ReminderSettings>(
      (Ref ref) => ref.read(notificationRepositoryProvider).loadReminders(),
      retry: noRetry,
    );

/// Seules les personnes qui ont un compte reçoivent des rappels.
final FutureProvider<List<PersonRef>> remindablePeopleProvider =
    FutureProvider.autoDispose<List<PersonRef>>(
      (Ref ref) async => <PersonRef>[
        for (final TeamMember m in await ref.watch(membersProvider.future))
          if (m.hasAccount) (id: m.id, name: m.name),
      ],
      retry: noRetry,
    );

class ReminderSettingsController extends AsyncActionNotifier {
  Future<bool> save(ReminderSettings settings) async {
    final bool ok =
        await run<bool>(() async {
          await ref
              .read(notificationRepositoryProvider)
              .saveReminders(settings);
          return true;
        }) ??
        false;
    if (ok) ref.invalidate(reminderSettingsProvider);
    return ok;
  }
}

final AsyncNotifierProvider<ReminderSettingsController, void>
reminderSettingsControllerProvider =
    AsyncNotifierProvider.autoDispose<ReminderSettingsController, void>(
      ReminderSettingsController.new,
    );
