import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/relative_time.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/presentation/notification_labels.dart';
import 'package:jobely/features/notifications/presentation/notification_target.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';
import 'package:jobely/features/notifications/presentation/providers/push_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Écrans 21 et 42 · Notifications (avec état vide).
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({this.open, super.key});

  /// Notification touchée sur le téléphone : sa page s'ouvre par-dessus.
  final String? open;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    if (widget.open != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
    }
  }

  Future<void> _openTapped() async {
    final NotificationList list;
    try {
      list = await ref.refresh(notificationsProvider.future);
    } on Object {
      return; // l'écran affiche déjà l'erreur
    }
    if (!mounted) return;
    for (final AppNotification n in list.items) {
      if (n.id == widget.open) return _open(n);
    }
  }

  Future<void> _enablePush() async {
    final bool enabled = await ref
        .read(pushControllerProvider.notifier)
        .enable();
    if (enabled || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.notifPhoneSettings)));
  }

  Future<void> _open(AppNotification n) async {
    if (n.isUnread) {
      // Sans attendre : un échec la laisse simplement non lue.
      ref
          .read(notificationsProvider.notifier)
          .markAsRead(n.id)
          .catchError((Object _) {});
    }
    final NotificationTarget? target = n.target;
    final bool newRights =
        n.kind == NotificationKind.roleGranted ||
        (target?.permission != null &&
            !(ref.read(sessionProvider)?.can(target!.permission!) ?? false));
    if (newRights) {
      try {
        await _reloadRights();
      } on Object catch (e) {
        if (context.mounted) AppFeedback.showError(context, e);
        return;
      }
      if (!context.mounted) return;
    }
    if (n.kind == NotificationKind.roleGranted) {
      context.go(AppRoutes.homePath); // les nouveaux onglets y sont visibles
    } else if (target != null) {
      if (target.location == AppRoutes.hoursPath && n.date != null) {
        ref.read(weekCursorProvider.notifier).show(n.date!);
      }
      if (target.tab) {
        context.go(target.location);
      } else {
        await context.push(target.location);
      }
    }
  }

  /// Les droits affichés datent de la connexion ; le serveur a pu en ajouter.
  Future<void> _reloadRights() async {
    final SessionNotifier session = ref.read(sessionProvider.notifier);
    final AppSession? fresh = await ref
        .read(authRepositoryProvider)
        .restoreSession();
    if (fresh != null) session.signedIn(fresh);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final NotificationListController controller = ref.read(
      notificationsProvider.notifier,
    );

    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } on Object catch (e) {
        if (context.mounted) AppFeedback.showError(context, e);
      }
    }

    return AppAsyncView<NotificationList>(
      value: ref.watch(notificationsProvider),
      onRetry: () => ref.invalidate(notificationsProvider),
      builder: (BuildContext _, NotificationList data) => AppTabPage(
        title: l10n.notificationsTitle,
        onRefresh: () => ref.refresh(notificationsProvider.future),
        children: <Widget>[
          if (ref.watch(pushControllerProvider) ==
              PushStatus.blocked) ...<Widget>[
            AppBanner(message: l10n.notifPhoneOff),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppLink(
                label: l10n.notifPhoneEnable,
                onPressed: () => run(_enablePush),
              ),
            ),
          ],
          AppSegmentedControl<bool>(
            selected: ref.watch(unreadOnlyProvider),
            onChanged: ref.read(unreadOnlyProvider.notifier).set,
            segments: <AppSegment<bool>>[
              AppSegment<bool>(value: false, label: l10n.notifFilterAll),
              AppSegment<bool>(
                value: true,
                label: l10n.notifFilterUnread(data.unread),
              ),
            ],
          ),
          if (data.unread > 0 && data.items.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppLink(
                label: l10n.notifMarkAllRead,
                onPressed: () => run(controller.markAllAsRead),
              ),
            )
          else
            AppSpacing.gapLg,
          if (data.items.isEmpty)
            SizedBox(
              height: 320,
              child: AppEmptyState(
                emoji: '🔔',
                title: l10n.notifEmptyTitle,
                message: l10n.notifEmptyMessage,
              ),
            )
          else
            AppListCard(
              children: <Widget>[
                for (final AppNotification n in data.items)
                  _Row(n, onTap: () => _open(n)),
              ],
            ),
          if (data.nextCursor != null) ...<Widget>[
            AppSpacing.gapMd,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.notifShowMore,
              onPressed: () => run(controller.loadMore),
            ),
          ],
          AppSpacing.gapLg,
          AppFootnote(l10n.notifFootnote),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.item, {required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String body = item.body(context);
    return AppListRow(
      title: item.title(context),
      subtitle: body.isEmpty ? null : body,
      leading: Semantics(
        label: item.isUnread ? context.l10n.notifUnread : null,
        child: Badge(
          isLabelVisible: item.isUnread,
          smallSize: 10,
          backgroundColor: context.colors.primary,
          child: AppIconBadge(icon: item.icon),
        ),
      ),
      trailing: Text(
        formatRelativeTime(context, item.createdAt),
        style: context.textStyles.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }
}
