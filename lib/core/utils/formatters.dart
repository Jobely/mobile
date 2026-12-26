import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:flutter/material.dart';

/// Formats de montants et de dates selon la langue.
abstract final class AppFormatters {
  static const Map<String, String> _symbols = <String, String>{
    'XOF': 'F CFA',
    'XAF': 'F CFA',
  };

  /// Devises écrites après le montant dans toutes les langues (« 9,840 F CFA »).
  /// Pour les autres, la langue décide : « 15,00 € » en français, « €15.00 » en anglais.
  static const Set<String> _alwaysAfter = <String>{
    'XOF',
    'XAF',
    'GNF',
    'RWF',
    'CDF',
    'MAD',
    'DZD',
    'TND',
  };

  static String money(Money value, String locale) {
    final String symbol = currencySymbol(value.currency, locale);
    final NumberFormat format = NumberFormat.currency(
      locale: locale,
      name: value.currency,
      symbol: symbol,
      customPattern: _alwaysAfter.contains(value.currency)
          ? '#,##0.00\u00A0\u00A4'
          : null,
    );
    final int digits = format.decimalDigits ?? 2;
    // En anglais, « CHF158.00 » serait illisible ; « €19.90 » reste correct.
    return format
        .format(value.minorUnits / math.pow(10, digits))
        .replaceFirstMapped(
          RegExp('([A-Za-z])(?=\\d)'),
          (Match m) => '${m[1]}\u00A0',
        );
  }

  static String currencySymbol(String currency, String locale) =>
      _symbols[currency] ??
      NumberFormat.simpleCurrency(
        locale: locale,
        name: currency,
      ).currencySymbol;

  /// « F CFA (XOF) », ou le code seul quand la devise n'a pas d'autre symbole.
  static String currencyLabel(String currency, String locale) {
    final String symbol = currencySymbol(currency, locale);
    return symbol == currency ? currency : '$symbol ($currency)';
  }

  /// Décimales de la devise : 0 pour le franc CFA, 2 pour l'euro.
  static int decimalDigits(String currency) =>
      NumberFormat.simpleCurrency(name: currency).decimalDigits ?? 2;

  /// « 150000 », « 12.50 » : la forme attendue par l'API.
  static String plainAmount(Money value) {
    final int digits = decimalDigits(value.currency);
    if (digits == 0) return '${value.minorUnits}';
    final String all = '${value.minorUnits.abs()}'.padLeft(digits + 1, '0');
    final int cut = all.length - digits;
    return '${value.isNegative ? '-' : ''}${all.substring(0, cut)}'
        '.${all.substring(cut)}';
  }

  static String date(DateTime value, String locale) =>
      DateFormat.yMMMMd(locale).format(value);

  static String _capitalize(String v) =>
      v.isEmpty ? v : v[0].toUpperCase() + v.substring(1);

  /// « Samedi 19 décembre ».
  static String weekdayDayMonth(DateTime value, String locale) =>
      _capitalize(DateFormat.MMMMEEEEd(locale).format(value));

  /// « 15 déc. ».
  static String dayMonthShort(DateTime value, String locale) =>
      DateFormat.MMMd(locale).format(value);

  /// « lun. 14 déc. ».
  static String weekdayDayMonthShort(DateTime value, String locale) =>
      DateFormat.MMMEd(locale).format(value);

  /// « décembre 2026 » (première lettre en majuscule).
  static String monthYear(DateTime value, String locale) =>
      _capitalize(DateFormat.yMMMM(locale).format(value));

  /// « 4 – 8 janv. » (ou avec mois différents : « 28 déc. – 3 janv. »).
  static String dateRange(DateTime start, DateTime end, String locale) {
    if (start.month == end.month && start.year == end.year) {
      return '${DateFormat.d(locale).format(start)} – '
          '${DateFormat.MMMd(locale).format(end)}';
    }
    return '${DateFormat.MMMd(locale).format(start)} – '
        '${DateFormat.MMMd(locale).format(end)}';
  }

  /// « 08:30 ».
  static String time(int hour, int minute, String locale) =>
      DateFormat.Hm(locale).format(DateTime(2000, 1, 1, hour, minute));
}

extension FormattersContext on BuildContext {
  String formatMoney(Money value) =>
      AppFormatters.money(value, Localizations.localeOf(this).toString());

  String formatDate(DateTime value) =>
      AppFormatters.date(value, Localizations.localeOf(this).toString());

  String get _locale => Localizations.localeOf(this).toString();

  String formatWeekdayDayMonth(DateTime value) =>
      AppFormatters.weekdayDayMonth(value, _locale);

  String formatDayMonth(DateTime value) =>
      AppFormatters.dayMonthShort(value, _locale);

  String formatWeekdayDayMonthShort(DateTime value) =>
      AppFormatters.weekdayDayMonthShort(value, _locale);

  /// « 25 déc. 2026, 14:05 ».
  String formatDayTime(DateTime value) =>
      '${DateFormat.yMMMd(_locale).format(value)}, '
      '${AppFormatters.time(value.hour, value.minute, _locale)}';

  String formatMonthYear(DateTime value) =>
      AppFormatters.monthYear(value, _locale);

  String formatDateRange(DateTime start, DateTime end) =>
      AppFormatters.dateRange(start, end, _locale);

  String formatTime(TimeOfDay value) =>
      AppFormatters.time(value.hour, value.minute, _locale);

  /// « lundi » (1) … « dimanche » (7).
  String formatWeekdayName(int day) =>
      DateFormat.EEEE(_locale)
          .format(DateTime(2024, 1, day)); // le 1er janvier 2024 est un lundi

  /// « lun. » (1) … « dim. » (7).
  String formatWeekdayShort(int day) =>
      DateFormat.E(_locale).format(DateTime(2024, 1, day));

  String formatDecimal(double value) =>
      NumberFormat.decimalPattern(_locale).format(value);

  /// « 2,5 jours », « −1 jour » ; [signed] : « +2,5 jours ».
  String formatDays(double days, {bool signed = false}) {
    final double value = days.abs();
    final l10n = AppLocalizations.of(this);
    // En français, le pluriel commence à 2 ; la bibliothèque arrondit 1,5 à 2.
    final String text = l10n.localeName == 'fr' && value > 1 && value < 2
        ? l10n.daysCount(1).replaceFirst('1', formatDecimal(value))
        : l10n.daysCount(value);
    if (days < 0) return '−$text';
    return signed && days > 0 ? '+$text' : text;
  }

  /// « 7 h 30 » / « 8 h » / « 45 min ».
  String formatDuration(int minutes) {
    final l10n = AppLocalizations.of(this);
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (h == 0) return l10n.durationMinutes(m);
    return m == 0
        ? l10n.durationHours(h)
        : l10n.durationHoursMinutes(h, m.toString().padLeft(2, '0'));
  }
}
