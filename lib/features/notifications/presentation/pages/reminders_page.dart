import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_people_sheet.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/notifications/domain/reminder_settings.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';

/// Rappels de l'entreprise : désactivés au départ, jamais bloquants.
class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<ReminderSettings>(
        value: ref.watch(reminderSettingsProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(reminderSettingsProvider),
        builder: (BuildContext _, ReminderSettings data) => _Form(data: data),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.data});

  final ReminderSettings data;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const List<int> _delays = <int>[1, 2, 3, 5, 7, 14, 30];
  static const List<int> _days = <int>[1, 2, 3, 5, 7, 10, 15, 20];

  /// Valeur « jamais » des listes, où `null` veut dire « rien de choisi ».
  static const int _never = 0;

  late HoursReminder _hours = widget.data.hours;
  late int _review = widget.data.reviewAfterDays ?? _never;
  late int _closeDay = widget.data.closeDay ?? _never;
  late int _sendHour = widget.data.sendHour;
  late List<PersonRef> _excluded = widget.data.excluded;

  bool get _any =>
      _hours != HoursReminder.off || _review != _never || _closeDay != _never;

  void _leave() => context.popOrGo(AppRoutes.notificationSettingsPath);

  Future<void> _save() async {
    final bool ok = await ref
        .read(reminderSettingsControllerProvider.notifier)
        .save(
          ReminderSettings(
            hours: _hours,
            reviewAfterDays: _review == _never ? null : _review,
            closeDay: _closeDay == _never ? null : _closeDay,
            sendHour: _sendHour,
            excluded: _excluded,
          ),
        );
    if (ok && mounted) _leave();
  }

  Future<void> _choosePeople() async {
    final List<PersonRef>? people = await showPeopleSheet(
      context,
      title: context.l10n.remindersExcluded,
      hint: context.l10n.remindersExcludedHint,
      chosen: _excluded,
      people: remindablePeopleProvider,
    );
    if (people != null && mounted) setState(() => _excluded = people);
  }

  /// Une valeur enregistrée hors des propositions reste affichée.
  static List<int> _choices(List<int> proposed, int current) =>
      <int>{_never, ...proposed, current}.toList()..sort();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(
      reminderSettingsControllerProvider,
    );
    final bool enabled = !action.isLoading;
    return AppFormPage(
      onBack: _leave,
      title: l10n.remindersTitle,
      subtitle: l10n.remindersIntro,
      bottom: AppButton(
        label: l10n.commonSave,
        isLoading: action.isLoading,
        onPressed: _save,
      ),
      children: <Widget>[
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapLg,
        ],
        AppDropdown<HoursReminder>(
          label: l10n.remindersHours,
          value: _hours,
          enabled: enabled,
          items: <AppDropdownItem<HoursReminder>>[
            AppDropdownItem<HoursReminder>(
              value: HoursReminder.off,
              label: l10n.remindersNever,
            ),
            AppDropdownItem<HoursReminder>(
              value: HoursReminder.daily,
              label: l10n.remindersDaily,
            ),
            AppDropdownItem<HoursReminder>(
              value: HoursReminder.weekly,
              label: l10n.remindersWeekly,
            ),
          ],
          onChanged: (HoursReminder? v) => setState(() => _hours = v!),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(switch (_hours) {
          HoursReminder.off => l10n.remindersHoursHint,
          HoursReminder.daily => l10n.remindersDailyHint,
          HoursReminder.weekly => l10n.remindersWeeklyHint,
        }),
        if (_hours != HoursReminder.off) ...<Widget>[
          AppSpacing.gapMd,
          AppListCard(
            children: <Widget>[
              AppListRow(
                title: l10n.remindersExcluded,
                subtitle: _excluded.isEmpty
                    ? l10n.remindersExcludedNone
                    : _excluded.map((PersonRef p) => p.name).join(', '),
                showChevron: true,
                onTap: enabled ? _choosePeople : null,
              ),
            ],
          ),
        ],
        AppSpacing.gapXl,
        AppDropdown<int>(
          label: l10n.remindersReview,
          value: _review,
          enabled: enabled,
          items: <AppDropdownItem<int>>[
            for (final int d in _choices(_delays, _review))
              AppDropdownItem<int>(
                value: d,
                label: d == _never
                    ? l10n.remindersNever
                    : l10n.remindersAfterDays(d),
              ),
          ],
          onChanged: (int? v) => setState(() => _review = v!),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.remindersReviewHint),
        AppSpacing.gapXl,
        AppDropdown<int>(
          label: l10n.remindersClose,
          value: _closeDay,
          enabled: enabled,
          items: <AppDropdownItem<int>>[
            for (final int d in _choices(_days, _closeDay))
              AppDropdownItem<int>(
                value: d,
                label: d == _never
                    ? l10n.remindersNever
                    : l10n.remindersFromDay(d),
              ),
          ],
          onChanged: (int? v) => setState(() => _closeDay = v!),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.remindersCloseHint),
        if (_any) ...<Widget>[
          AppSpacing.gapXl,
          AppDropdown<int>(
            label: l10n.remindersHour,
            value: _sendHour,
            enabled: enabled,
            items: <AppDropdownItem<int>>[
              for (int h = 7; h <= 19; h++)
                AppDropdownItem<int>(
                  value: h,
                  label: context.formatTime(TimeOfDay(hour: h, minute: 0)),
                ),
            ],
            onChanged: (int? v) => setState(() => _sendHour = v!),
          ),
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.remindersHourHint),
        ],
        AppSpacing.gapLg,
        AppFootnote(l10n.remindersNote),
      ],
    );
  }
}
