import 'package:cupertino_ui/cupertino_ui.dart'
    hide GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class JobelyApp extends ConsumerWidget {
  const JobelyApp({super.key});

  /// Langue de secours quand la langue de l'appareil n'est pas supportée.
  static const Locale fallbackLocale = Locale('fr');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (BuildContext ctx) => AppLocalizations.of(ctx).appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback:
          (Locale? locale, Iterable<Locale> supported) {
        for (final Locale s in supported) {
          if (s.languageCode == locale?.languageCode) return s;
        }
        return fallbackLocale;
      },
    );
  }
}
