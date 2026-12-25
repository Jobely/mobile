import 'package:jobely/app/localization/generated/app_localizations.dart';

/// Nom affiché d'un appareil ; les anciennes versions n'envoyaient que le système.
String deviceName(String? label, AppLocalizations l10n) => switch (label) {
  null || '' => l10n.deviceUnknown,
  'android' => 'Android',
  'iOS' => 'iPhone, iPad',
  _ => label,
};
