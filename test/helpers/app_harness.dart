import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import 'fake_api.dart';

class _Session extends SessionNotifier {
  _Session(
    this._permissions,
    this._email,
    this._emailVerified,
    this._mfa,
    this._deletion,
  );

  final Set<String> _permissions;
  final String _email;
  final bool _emailVerified;
  final MfaStatus _mfa;
  final CompanyDeletion? _deletion;

  @override
  AppSession? build() => AppSession(
    userId: 'u1',
    displayName: 'Awa Koffi',
    firstName: 'Awa',
    permissions: _permissions,
    email: _email,
    emailVerified: _emailVerified,
    mfa: _mfa,
    teamName: 'Atelier',
    deletion: _deletion,
  );
}

/// Vraie application (routes et dépôts réels) devant le serveur fictif.
/// Sans [api], seuls les dépôts donnés dans [overrides] répondent.
Future<void> openApp(
  WidgetTester tester,
  FakeApi? api,
  String location, {
  required Set<String> permissions,
  List<Override> overrides = const <Override>[],
  String email = '',
  bool emailVerified = true,
  MfaStatus mfa = const MfaStatus(),
  CompanyDeletion? deletion,
  bool signedIn = true,
}) async {
  tester.view
    ..physicalSize = const Size(1170, 3600)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      if (api != null) ...apiOverrides(client: api.client),
      if (signedIn)
        sessionProvider.overrideWith(
          () => _Session(permissions, email, emailVerified, mfa, deletion),
        ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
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
  await tester.pumpAndSettle();
}
