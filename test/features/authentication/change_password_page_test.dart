import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import '../../helpers/fake_auth_repository.dart';

/// Enregistre ce qui est envoyé ; peut refuser le mot de passe actuel.
class _Repository extends FakeAuthRepository {
  final List<(String?, String)> sent = <(String?, String)>[];
  bool refuse = false;

  @override
  Future<AppSession> changePassword({
    required String newPassword,
    String? current,
  }) async {
    sent.add((current, newPassword));
    if (refuse) throw const AppFailure(AppFailureType.currentPasswordInvalid);
    return super.changePassword(newPassword: newPassword, current: current);
  }
}

void main() {
  /// Application avec le vrai routeur, ouverte sur [location].
  Future<(GoRouter, _Repository)> open(
    WidgetTester tester, {
    required bool imposed,
    required String location,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final _Repository repo = _Repository();
    final ProviderContainer container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container
        .read(sessionProvider.notifier)
        .signedIn(
          AppSession(
            userId: 'u1',
            displayName: 'Afi',
            firstName: 'Afi',
            passwordChangeRequired: imposed,
          ),
        );
    final GoRouter router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(location);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return (router, repo);
  }

  String path(GoRouter r) => r.state.matchedLocation;
  Finder field(int i) => find.byType(TextFormField).at(i);
  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('mot de passe provisoire : changement imposé, puis accueil', (
    WidgetTester tester,
  ) async {
    final (GoRouter router, _Repository repo) = await open(
      tester,
      imposed: true,
      location: AppRoutes.homePath,
    );
    expect(path(router), AppRoutes.changePasswordPath);
    expect(find.text('Choisissez un mot de passe'), findsOneWidget);
    expect(find.text('Mot de passe actuel'), findsNothing);
    expect(find.text('Se déconnecter'), findsOneWidget);

    await tester.enterText(field(0), 'Motdepasse-2026');
    await tester.enterText(field(1), 'Autre-2026-abcd');
    await save(tester);
    expect(repo.sent, isEmpty); // confirmation différente

    await tester.enterText(field(1), 'Motdepasse-2026');
    await save(tester);
    expect(repo.sent, <(String?, String)>[(null, 'Motdepasse-2026')]);
    expect(path(router), AppRoutes.homePath);
  });

  testWidgets('changement volontaire : mot de passe actuel demandé', (
    WidgetTester tester,
  ) async {
    final (GoRouter router, _Repository repo) = await open(
      tester,
      imposed: false,
      location: AppRoutes.changePasswordPath,
    );
    repo.refuse = true;
    expect(find.text('Se déconnecter'), findsNothing);
    await tester.enterText(field(0), 'ancien');
    await tester.enterText(field(1), 'Motdepasse-2026');
    await tester.enterText(field(2), 'Motdepasse-2026');
    await save(tester);
    expect(repo.sent, <(String?, String)>[('ancien', 'Motdepasse-2026')]);
    expect(find.text('Le mot de passe actuel est incorrect.'), findsOneWidget);
    expect(path(router), AppRoutes.changePasswordPath);
  });
}
