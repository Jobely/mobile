import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Langue demandée au serveur, la même que celle des écrans : anglais si le
/// téléphone est en anglais, sinon français. Le serveur traduit ainsi les
/// textes de départ fournis par Jobely ; ceux de l'entreprise restent tels quels.
class AppLanguage extends Notifier<String> with WidgetsBindingObserver {
  @override
  String build() {
    final WidgetsBinding binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return _of(binding.platformDispatcher.locales);
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      state = _of(locales ?? const <Locale>[]);

  /// La première langue du téléphone, comme `localeResolutionCallback`.
  static String _of(List<Locale> locales) =>
      locales.firstOrNull?.languageCode == 'en' ? 'en' : 'fr';
}

final NotifierProvider<AppLanguage, String> appLanguageProvider =
    NotifierProvider<AppLanguage, String>(AppLanguage.new);
