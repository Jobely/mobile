import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';

/// Cloche de l'accueil, avec le nombre de notifications non lues.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Sans réponse du serveur : aucun nombre, plutôt qu'un nombre faux.
    final int unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    return IconButton(
      tooltip: unread > 0
          ? l10n.notifBellUnread(unread)
          : l10n.notificationsTitle,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: ExcludeSemantics(child: Text(unread > 99 ? '99+' : '$unread')),
        child: const Icon(Icons.notifications_none_rounded),
      ),
      onPressed: () async {
        await context.push(AppRoutes.notificationsPath);
        if (context.mounted) ref.invalidate(unreadNotificationsProvider);
      },
    );
  }
}
