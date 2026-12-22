import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/notifications/data/unconfigured_notification_repository.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>(
      (Ref ref) => const UnconfiguredNotificationRepository(),
    );

final FutureProvider<List<AppNotification>> notificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>(
      (Ref ref) => ref.read(notificationRepositoryProvider).loadNotifications(),
      retry: noRetry,
    );
