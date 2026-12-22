import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/relative_time.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';

class _UnreadOnly extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final NotifierProvider<_UnreadOnly, bool> _unreadOnlyProvider =
    NotifierProvider.autoDispose<_UnreadOnly, bool>(_UnreadOnly.new);

/// Écrans 21 et 42 · Notifications (avec état vide).
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  String _category(BuildContext context, NotificationCategory c) {
    final l10n = context.l10n;
    return switch (c) {
      NotificationCategory.hours => l10n.notifCategoryHours,
      NotificationCategory.leave => l10n.notifCategoryLeave,
      NotificationCategory.payroll => l10n.notifCategoryPayroll,
      NotificationCategory.team => l10n.notifCategoryTeam,
      NotificationCategory.security => l10n.notifCategorySecurity,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<List<AppNotification>> items = ref.watch(
      notificationsProvider,
    );
    final bool unreadOnly = ref.watch(_unreadOnlyProvider);

    return AppAsyncView<List<AppNotification>>(
      value: items,
      onRetry: () => ref.invalidate(notificationsProvider),
      builder: (BuildContext _, List<AppNotification> all) {
        final int unread = all.where((AppNotification n) => n.isUnread).length;
        final List<AppNotification> shown = unreadOnly
            ? all.where((AppNotification n) => n.isUnread).toList()
            : all;
        return AppTabPage(
          title: l10n.notificationsTitle,
          onRefresh: () => ref.refresh(notificationsProvider.future),
          children: <Widget>[
            AppSegmentedControl<bool>(
              selected: unreadOnly,
              onChanged: ref.read(_unreadOnlyProvider.notifier).set,
              segments: <AppSegment<bool>>[
                AppSegment<bool>(value: false, label: l10n.notifFilterAll),
                AppSegment<bool>(
                  value: true,
                  label: l10n.notifFilterUnread(unread),
                ),
              ],
            ),
            AppSpacing.gapLg,
            if (shown.isEmpty)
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
                  for (final AppNotification n in shown)
                    AppListRow(
                      title: n.title,
                      subtitle: '${_category(context, n.category)} · ${n.body}',
                      leading: n.isUnread
                          ? Icon(
                              Icons.circle,
                              size: 10,
                              color: context.colors.primary,
                            )
                          : const SizedBox(width: 10),
                      trailing: Text(
                        formatRelativeTime(context, n.createdAt),
                        style: context.textStyles.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      onTap: () => context.go(AppRoutes.homePath),
                    ),
                ],
              ),
            AppSpacing.gapLg,
            AppFootnote(l10n.notifFootnote),
          ],
        );
      },
    );
  }
}
