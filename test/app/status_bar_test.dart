import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/app/app.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/authentication/presentation/pages/login_page.dart';
import 'package:jobely/features/authentication/presentation/pages/welcome_page.dart';

import '../helpers/fake_api.dart';

void main() {
  /// Accueil (fond sombre), connexion (sans barre de titre), puis retour.
  Future<void> check(WidgetTester tester, Brightness icons) async {
    final FakeApi api = FakeApi(
      (_) async => (401, <String, dynamic>{'code': 'unauthorized'}),
      refreshToken: null,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: apiOverrides(client: api.client),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const JobelyApp()),
    );
    for (final (String path, Type page, Brightness expected)
        in <(String, Type, Brightness)>[
          (AppRoutes.welcomePath, WelcomePage, Brightness.light),
          (AppRoutes.loginPath, LoginPage, icons),
          (AppRoutes.welcomePath, WelcomePage, Brightness.light),
        ]) {
      container.read(appRouterProvider).go(path);
      // Pas de pumpAndSettle : l'écran de démarrage s'anime sans fin.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(page), findsOneWidget);
      final SystemUiOverlayStyle? style = SystemChrome.latestStyle;
      expect(style?.statusBarIconBrightness, expected, reason: path);
      // iOS : luminosité du fond, à l'inverse des icônes.
      expect(style?.statusBarBrightness, isNot(expected), reason: path);
    }
  }

  const TargetPlatformVariant mobiles = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  testWidgets(
    "thème clair : icônes sombres, sauf sur le fond sombre de l'accueil",
    (WidgetTester tester) => check(tester, Brightness.dark),
    variant: mobiles,
  );

  testWidgets('thème sombre : icônes claires', (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await check(tester, Brightness.light);
  }, variant: mobiles);
}
