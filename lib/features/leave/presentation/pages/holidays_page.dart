import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Jours fériés de l'entreprise, année par année.
class HolidaysPage extends ConsumerStatefulWidget {
  const HolidaysPage({super.key});

  @override
  ConsumerState<HolidaysPage> createState() => _HolidaysPageState();
}

class _HolidaysPageState extends ConsumerState<HolidaysPage> {
  int _year = DateTime.now().year;

  Future<void> _add() async {
    final _NewHoliday? day = await showModalBottomSheet<_NewHoliday>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HolidayForm(year: _year),
    );
    if (day == null) return;
    await ref
        .read(leaveSetupControllerProvider.notifier)
        .addHoliday(date: day.date, name: day.name, halfDay: day.halfDay);
  }

  Future<void> _remove(Holiday h) async {
    final l10n = context.l10n;
    final bool ok = await AppDialog.confirm(
      context,
      title: l10n.holidayRemoveTitle,
      message: '${h.name} · ${context.formatDate(h.date)}',
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (ok) {
      await ref.read(leaveSetupControllerProvider.notifier).removeHoliday(h.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(leaveSetupControllerProvider);
    return AppAsyncView<List<Holiday>>(
      value: ref.watch(holidaysProvider(_year)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(holidaysProvider(_year)),
      builder: (BuildContext context, List<Holiday> days) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.leaveSettingsPath),
        title: l10n.holidaysTitle,
        subtitle: l10n.holidaysIntro,
        bottom: AppButton(
          label: l10n.holidayAdd,
          icon: Icons.add_rounded,
          isLoading: action.isLoading,
          onPressed: _add,
        ),
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                tooltip: l10n.holidaysPreviousYear,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(() => _year--),
              ),
              Expanded(
                child: Text(
                  '$_year',
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.holidaysNextYear,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => setState(() => _year++),
              ),
            ],
          ),
          AppSpacing.gapLg,
          if (action.hasError && !action.isLoading) ...<Widget>[
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(action.error!, l10n),
            ),
            AppSpacing.gapMd,
          ],
          if (days.isEmpty)
            AppBanner(message: l10n.holidaysEmpty)
          else
            AppListCard(
              children: <Widget>[
                for (final Holiday h in days)
                  AppListRow(
                    title: h.name,
                    subtitle: <String>[
                      context.formatWeekdayDayMonth(h.date),
                      if (h.halfDay) l10n.holidayHalfDay,
                    ].join(' · '),
                    trailing: IconButton(
                      tooltip: l10n.commonDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: action.isLoading ? null : () => _remove(h),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

typedef _NewHoliday = ({DateTime date, String name, bool halfDay});

class _HolidayForm extends StatefulWidget {
  const _HolidayForm({required this.year});

  final int year;

  @override
  State<_HolidayForm> createState() => _HolidayFormState();
}

class _HolidayFormState extends State<_HolidayForm> {
  final TextEditingController _name = TextEditingController();
  DateTime? _date;
  bool _halfDay = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String name = _name.text.trim();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.holidayAdd, style: context.textStyles.titleLarge),
          AppSpacing.gapLg,
          AppTextField(
            label: l10n.holidayName,
            controller: _name,
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.gapLg,
          AppDateField(
            label: l10n.holidayDate,
            value: _date,
            firstDate: DateTime(widget.year),
            lastDate: DateTime(widget.year, 12, 31),
            onChanged: (DateTime d) => setState(() => _date = d),
          ),
          AppSpacing.gapSm,
          AppToggleRow(
            label: l10n.holidayHalfDay,
            value: _halfDay,
            onChanged: (bool v) => setState(() => _halfDay = v),
          ),
          AppSpacing.gapLg,
          AppButton(
            label: l10n.commonSave,
            onPressed: _date == null || name.isEmpty
                ? null
                : () =>
                      Navigator.of(context)
                          .pop((date: _date!, name: name, halfDay: _halfDay)),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
