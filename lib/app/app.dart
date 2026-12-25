import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/dev/dev_overlay.dart';
import 'package:jobely/features/notifications/presentation/providers/push_providers.dart';

class JobelyApp extends ConsumerWidget {
  const JobelyApp({super.key});

  /// Langue de secours quand la langue de l'appareil n'est pas supportée.
  static const Locale fallbackLocale = Locale('fr');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..listen(pushControllerProvider, (_, _) {})
      ..listen(pushToOpenProvider, (_, PushTap? tap) {
        if (tap == null) return;
        // Après l'ouverture de l'accueil, qui suit la reprise de la session.
        Future<void>(() {
          if (!context.mounted) return;
          ref.read(pushTapProvider.notifier).clear();
          ref
              .read(appRouterProvider)
              .go(AppRoutes.notificationsLocation(tap.notificationId));
        });
      });
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (BuildContext ctx) => AppLocalizations.of(ctx).appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(appRouterProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (Locale? locale, Iterable<Locale> supported) {
        for (final Locale s in supported) {
          if (s.languageCode == locale?.languageCode) return s;
        }
        return fallbackLocale;
      },
      builder: (BuildContext context, Widget? child) =>
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.systemBars(Theme.of(context)),
            // Accès rapide à la galerie d'écrans, en mode démo (debug) seulement.
            child: DevOverlay(child: child ?? const SizedBox.shrink()),
          ),
    );
  }
}
