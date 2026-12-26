import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/navigation/nav_destinations.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/features/session/data/api_session.dart';
import 'package:jobely/features/session/domain/app_session.dart';

const JsonMap _me = <String, dynamic>{
  'user': <String, dynamic>{'id': 'u', 'email': 'afi@exemple.test'},
  'company': <String, dynamic>{'id': 'c', 'displayName': 'Atelier'},
  'employee': null,
  'permissions': <String>['employees.view'],
  'subscriptionActive': true,
};

void main() {
  group('AppSession.navProfile', () {
    test('est déduit des permissions', () {
      expect(DemoSessions.employee.navProfile, NavProfile.employee);
      expect(DemoSessions.manager.navProfile, NavProfile.manager);
      expect(DemoSessions.finance.navProfile, NavProfile.finance);
      expect(DemoSessions.admin.navProfile, NavProfile.admin);
    });

    test('une responsabilité limitée ouvre aussi « Mon équipe »', () {
      AppSession session(Set<String> permissions, {bool seesOthers = false}) =>
          AppSession(
            userId: 'u',
            displayName: 'Afi',
            firstName: 'Afi',
            permissions: permissions,
            seesOthers: seesOthers,
          );
      const String view = AppPermissions.employeesView;
      expect(session(<String>{view}).navProfile, NavProfile.employee);
      expect(
        session(<String>{view}, seesOthers: true).navProfile,
        NavProfile.manager,
      );
      expect(
        session(<String>{view, AppPermissions.projectsManage}).navProfile,
        NavProfile.manager,
      );
    });

    test('« voir les fiches » ne compte pas quand il ne vaut que pour soi', () {
      bool seesOthers(String scopeRule) => sessionFromJson(<String, dynamic>{
        ..._me,
        'permissionGrants': <JsonMap>[
          <String, dynamic>{'code': 'employees.view', 'scopeRule': scopeRule},
          <String, dynamic>{'code': 'leave.view', 'scopeRule': 'company'},
        ],
      }).seesOthers;
      expect(seesOthers('self'), isFalse);
      expect(seesOthers('assignment'), isTrue);
      expect(sessionFromJson(_me).seesOthers, isFalse);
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
    test('5 onglets pour un collaborateur, 4 pour les autres', () {
      expect(navDestinationsFor(NavProfile.employee), hasLength(5));
      for (final NavProfile p in <NavProfile>[
        NavProfile.manager,
        NavProfile.finance,
        NavProfile.admin,
      ]) {
        expect(navDestinationsFor(p), hasLength(4));
      }
    });

    test('Jobe au milieu, sauf pour un collaborateur', () {
      for (final NavProfile p in <NavProfile>[
        NavProfile.manager,
        NavProfile.finance,
        NavProfile.admin,
      ]) {
        final List<AppNavDestination> tabs = navDestinationsFor(
          p,
          assistant: true,
        );
        expect(tabs, hasLength(5));
        expect(tabs[2].path, AppRoutes.assistantPath);
      }
      expect(
        navDestinationsFor(
          NavProfile.employee,
          assistant: true,
        ).map((AppNavDestination d) => d.path),
        isNot(contains(AppRoutes.assistantPath)),
      );
    });

    test("sans droit sur les absences, l'onglet Congés montre les siennes", () {
      List<String> paths({required bool reviewsLeave}) => <String>[
        for (final AppNavDestination d in navDestinationsFor(
          NavProfile.manager,
          reviewsLeave: reviewsLeave,
        ))
          d.path,
      ];
      expect(paths(reviewsLeave: true), contains(AppRoutes.teamLeavePath));
      expect(paths(reviewsLeave: false), contains(AppRoutes.leavePath));
      expect(
        paths(reviewsLeave: false),
        isNot(contains(AppRoutes.teamLeavePath)),
      );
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
