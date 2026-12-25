import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';
import 'package:jobely/features/notifications/presentation/widgets/push_blocked_banner.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Chacun choisit ce qui fait sonner son téléphone.
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  /// Un choix à la fois : chaque envoi contient toutes les catégories.
  bool _saving = false;

  Future<void> _set(NotificationCategory category, bool value) async {
    setState(() => _saving = true);
    try {
      await ref.read(ringingProvider.notifier).setRinging(category, value);
    } on Object catch (e) {
      if (mounted) AppFeedback.showError(context, e);
    }
    if (mounted) setState(() => _saving = false);
  }

  static (String, String) _texts(
    NotificationCategory category,
    AppLocalizations l10n,
  ) => switch (category) {
    NotificationCategory.hours => (
      l10n.notifCategoryHours,
      l10n.notifCategoryHoursHint,
    ),
    NotificationCategory.leave => (
      l10n.notifCategoryLeave,
      l10n.notifCategoryLeaveHint,
    ),
    NotificationCategory.payroll => (
      l10n.notifCategoryPayroll,
      l10n.notifCategoryPayrollHint,
    ),
    NotificationCategory.team => (
      l10n.notifCategoryTeam,
      l10n.notifCategoryTeamHint,
    ),
    NotificationCategory.reminder => (
      l10n.notifCategoryReminder,
      l10n.notifCategoryReminderHint,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppAsyncView<Set<NotificationCategory>>(
      value: ref.watch(ringingProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(ringingProvider),
      builder: (BuildContext context, Set<NotificationCategory> ringing) =>
          AppFormPage(
            onBack: () => context.popOrGo(AppRoutes.notificationsPath),
            title: l10n.notifSettingsTitle,
            subtitle: l10n.notifSettingsIntro,
            children: <Widget>[
              const PushBlockedBanner(),
              AppListCard(
                children: <Widget>[
                  for (final NotificationCategory c
                      in NotificationCategory.values)
                    AppToggleRow(
                      label: _texts(c, l10n).$1,
                      hint: _texts(c, l10n).$2,
                      value: ringing.contains(c),
                      onChanged: _saving ? null : (bool v) => _set(c, v),
                    ),
                ],
              ),
              AppSpacing.gapSm,
              AppFootnote.hint(l10n.notifSettingsQuiet),
              if (ref.can(AppPermissions.companySettingsManage) ||
                  ref.can(AppPermissions.attendanceClosePeriod)) ...<Widget>[
                AppSpacing.gapXl,
                AppListCard(
                  children: <Widget>[
                    AppListRow(
                      title: l10n.remindersTitle,
                      subtitle: l10n.remindersRowHint,
                      leading: const AppIconBadge(icon: Icons.alarm_rounded),
                      showChevron: true,
                      onTap: () => context.push(AppRoutes.remindersPath),
                    ),
                  ],
                ),
              ],
            ],
          ),
    );
  }
}
