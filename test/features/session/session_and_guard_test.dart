import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/navigation/nav_destinations.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/features/session/domain/app_session.dart';

void main() {
  group('AppSession.navProfile', () {
    test('est déduit des permissions', () {
      expect(DemoSessions.employee.navProfile, NavProfile.employee);
      expect(DemoSessions.manager.navProfile, NavProfile.manager);
      expect(DemoSessions.finance.navProfile, NavProfile.finance);
      expect(DemoSessions.admin.navProfile, NavProfile.admin);
    });
  });

  test("le jeton d'invitation est lu dans le fragment du lien", () {
    expect(
      invitationToken(Uri.parse('https://app.test/activate#token=abc')),
      'abc',
    );
    expect(invitationToken(Uri.parse('/activate?token=abc')), 'abc');
    expect(invitationToken(Uri.parse('/activate')), '');
  });

  group('sessionGuard', () {
    test("renvoie vers la connexion sans session sur l'espace connecté", () {
      expect(sessionGuard(AppRoutes.homePath, null), AppRoutes.loginPath);
      expect(sessionGuard(AppRoutes.rolesPath, null), AppRoutes.loginPath);
      expect(sessionGuard(AppRoutes.hoursPath, null), AppRoutes.loginPath);
    });

    test('laisse passer les écrans publics et le parcours onboarding', () {
      expect(sessionGuard(AppRoutes.welcomePath, null), isNull);
      expect(sessionGuard(AppRoutes.plansPath, null), isNull);
      expect(sessionGuard(AppRoutes.inviteTeamPath, null), isNull);
      expect(sessionGuard(AppRoutes.privacyPath, null), isNull);
    });

    test("dirige l'administrateur vers la régularisation du paiement", () {
      final AppSession restricted = DemoSessions.admin.copyWith(
        billingRestricted: true,
      );
      expect(
        sessionGuard(AppRoutes.homePath, restricted),
        AppRoutes.restrictedPath,
      );
      expect(sessionGuard(AppRoutes.restrictedPath, restricted), isNull);
      // Un collaborateur n'est pas redirigé : le serveur applique les restrictions.
      expect(
        sessionGuard(
          AppRoutes.homePath,
          DemoSessions.employee.copyWith(billingRestricted: true),
        ),
        isNull,
      );
    });
  });

  test('mot de passe provisoire : seul son changement est accessible', () {
    const AppSession temporary = AppSession(
      userId: 'u',
      displayName: 'Afi',
      firstName: 'Afi',
      passwordChangeRequired: true,
    );
    for (final String path in <String>[
      AppRoutes.startupPath,
      AppRoutes.loginPath,
      AppRoutes.homePath,
      AppRoutes.plansPath,
      AppRoutes.inviteTeamPath,
      AppRoutes.teamPath,
    ]) {
      expect(sessionGuard(path, temporary), AppRoutes.changePasswordPath);
    }
    expect(sessionGuard(AppRoutes.changePasswordPath, temporary), isNull);
    expect(sessionGuard(AppRoutes.privacyPath, temporary), isNull);
    expect(
      temporary.copyWith(billingRestricted: true).passwordChangeRequired,
      isTrue,
    );
    expect(
      sessionGuard(AppRoutes.changePasswordPath, null),
      AppRoutes.loginPath,
    );
  });

  group('navDestinationsFor', () {
    test('5 onglets collaborateur et responsable, 4 pour paie et admin', () {
      expect(navDestinationsFor(NavProfile.employee), hasLength(5));
      expect(navDestinationsFor(NavProfile.manager), hasLength(5));
      expect(navDestinationsFor(NavProfile.finance), hasLength(4));
      expect(navDestinationsFor(NavProfile.admin), hasLength(4));
    });

    test("chaque onglet pointe vers une route de l'application", () {
      for (final NavProfile p in NavProfile.values) {
        for (final AppNavDestination d in navDestinationsFor(p)) {
          expect(d.path, startsWith('/'));
        }
      }
    });
  });
}
