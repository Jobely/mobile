import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_button.dart';

Widget _pickerShell({
  required BuildContext context,
  required String label,
  required String? valueText,
  required IconData icon,
  required VoidCallback? onTap,
  required String? errorText,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      ExcludeSemantics(
        child: Text(
          label,
          style: context.textStyles.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      AppSpacing.gapXs,
      Semantics(
        button: true,
        label: label,
        value: valueText,
        child: InkWell(
          onTap: onTap,
          child: InputDecorator(
            isEmpty: valueText == null,
            decoration: InputDecoration(
              errorText: errorText,
              suffixIcon: Icon(icon),
            ),
            child: Text(valueText ?? '', style: context.textStyles.bodyLarge),
          ),
        ),
      ),
    ],
  );
}

/// Sélecteur de date (feuille système).
class AppDateField extends StatelessWidget {
  const AppDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.enabled = true,
    this.requiredField = true,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool enabled;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey<DateTime?>(value),
      initialValue: value,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (DateTime? v) =>
          requiredField && v == null ? context.l10n.validationRequired : null,
      builder: (FormFieldState<DateTime> state) => _pickerShell(
        context: context,
        label: label,
        valueText: value == null
            ? null
            : value!.year == DateTime.now().year
            ? context.formatWeekdayDayMonthShort(value!)
            : context.formatDate(value!),
        icon: Icons.calendar_today_outlined,
        errorText: state.errorText,
        onTap: !enabled
            ? null
            : () async {
                final DateTime wanted = value ?? DateTime.now();
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: wanted.isBefore(firstDate)
                      ? firstDate
                      : (wanted.isAfter(lastDate) ? lastDate : wanted),
                  firstDate: firstDate,
                  lastDate: lastDate,
                );
                if (picked != null) onChanged(picked);
              },
      ),
    );
  }
}

/// Sélecteur d'heure : on choisit sur le cadran, sans clavier.
class AppTimeField extends StatelessWidget {
  const AppTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    this.requiredField = true,
    super.key,
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;

  /// Erreur calculée par l'écran (ex. fin avant début).
  final String? errorText;
  final bool enabled;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return FormField<TimeOfDay>(
      key: ValueKey<String>('${value?.hour}:${value?.minute}:$errorText'),
      initialValue: value,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (TimeOfDay? v) {
        if (requiredField && v == null) return context.l10n.validationRequired;
        return errorText;
      },
      builder: (FormFieldState<TimeOfDay> state) => _pickerShell(
        context: context,
        label: label,
        valueText: value == null ? null : context.formatTime(value!),
        icon: Icons.schedule_outlined,
        errorText: errorText ?? state.errorText,
        onTap: !enabled
            ? null
            : () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: value ?? const TimeOfDay(hour: 9, minute: 0),
                  initialEntryMode: TimePickerEntryMode.dialOnly,
                );
                if (picked != null) onChanged(picked);
              },
      ),
    );
  }
}

/// Sélecteur de durée : heures et minutes sur deux molettes, sans clavier.
class AppDurationField extends StatelessWidget {
  const AppDurationField({
    required this.label,
    required this.minutes,
    required this.onChanged,
    this.zeroLabel,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  /// Texte affiché pour une durée nulle.
  final String? zeroLabel;
  final String? errorText;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    int picked = minutes;
    final bool? confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: ctx.textStyles.titleLarge),
              Center(
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hm,
                  initialTimerDuration: Duration(minutes: minutes),
                  onTimerDurationChanged: (Duration d) => picked = d.inMinutes,
                ),
              ),
              AppSpacing.gapLg,
              AppButton(
                label: ctx.l10n.commonConfirm,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed ?? false) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => _pickerShell(
    context: context,
    label: label,
    valueText: minutes == 0 && zeroLabel != null
        ? zeroLabel
        : context.formatDuration(minutes),
    icon: Icons.timer_outlined,
    errorText: errorText,
    onTap: enabled ? () => _pick(context) : null,
  );
}
