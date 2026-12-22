import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';

/// « 12 min », « 2 h », « Hier », « 12 déc. ».
String formatRelativeTime(
  BuildContext context,
  DateTime value, {
  DateTime? now,
}) {
  final l10n = context.l10n;
  final DateTime ref = now ?? DateTime.now();
  final Duration diff = ref.difference(value);
  final DateTime today = DateTime(ref.year, ref.month, ref.day);
  final DateTime day = DateTime(value.year, value.month, value.day);
  final int dayGap = today.difference(day).inDays;

  if (diff.inMinutes < 1) return l10n.timeNow;
  if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
  if (dayGap == 0) return l10n.timeHoursAgo(diff.inHours);
  if (dayGap == 1) return l10n.timeYesterday;
  return context.formatDayMonth(value);
}
