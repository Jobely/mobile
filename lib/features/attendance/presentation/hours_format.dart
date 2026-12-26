import 'package:flutter/material.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';

extension LocalTimeOfDay on LocalTime {
  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);
}

extension WorkCategoryNames on List<WorkCategory> {
  String get names => map((WorkCategory c) => c.name).join(', ');
}

extension HoursFormat on BuildContext {
  /// « 08:30 – 17:00 » ou « 22:00 – 06:00 (lendemain) ».
  String formatHoursRange(
    LocalTime start,
    LocalTime end, {
    required bool endsNextDay,
  }) {
    final String range =
        '${formatTime(start.timeOfDay)} – ${formatTime(end.timeOfDay)}';
    return endsNextDay ? l10n.hoursRangeNextDay(range) : range;
  }
}
