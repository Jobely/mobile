import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/presentation/audit_labels.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_api.dart';

JsonMap _entry(
  String id,
  String action,
  String? category, {
  String outcome = 'success',
  bool automatic = false,
  bool about = false,
}) => <String, dynamic>{
  'id': id,
  'at': '2026-12-24T10:00:00Z',
  'action': action,
  'category': category,
  'outcome': outcome,
  'actor': automatic
      ? null
      : <String, dynamic>{'id': 'e1', 'firstName': 'Awa', 'lastName': 'K.'},
  'about': about
      ? <String, dynamic>{'id': 'e2', 'firstName': 'Kossi', 'lastName': 'M.'}
      : null,
};

Future<(int, Object?)> _server(http.Request r) async {
  if (r.url.path == '/auth/refresh') return (200, FakeApi.session(1));
  if (r.url.path != '/audit') return (404, null);
  final Map<String, String> q = r.url.queryParameters;
  if (q['category'] == 'roles') {
    return (200, <String, dynamic>{'items': <JsonMap>[], 'nextCursor': null});
  }
  return (
    200,
    q['cursor'] == '7'
        ? <String, dynamic>{
            'items': <JsonMap>[
              _entry(
                '6',
                'company.provisioned',
                'subscription',
                automatic: true,
              ),
            ],
            'nextCursor': null,
          }
        : <String, dynamic>{
            'items': <JsonMap>[
              _entry('9', 'compensation.changed', 'payroll', about: true),
              _entry('8', 'access.denied', 'access', outcome: 'denied'),
              _entry('7', 'nouveau.module', null),
            ],
            'nextCursor': '7',
          },
  );
}

void main() {
  testWidgets('journal : auteur, personne concernée, suite et rubriques', (
    WidgetTester tester,
  ) async {
    final FakeApi api = FakeApi(_server);
    await openApp(
      tester,
      api,
      AppRoutes.auditPath,
      permissions: const <String>{AppPermissions.auditView},
    );
    expect(find.text('Rémunération modifiée'), findsOneWidget);
    expect(find.textContaining('Concerne Kossi M.'), findsOneWidget);
    expect(find.text('Refusé'), findsOneWidget);
    expect(find.text('Autre opération'), findsOneWidget);

    await tester.tap(find.text('Afficher plus'));
    await tester.pumpAndSettle();
    expect(find.text('Entreprise créée'), findsOneWidget);
    expect(find.textContaining('Automatique'), findsOneWidget);
    expect(find.text('Afficher plus'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Rôles'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune entrée'), findsOneWidget);
    expect(api.requests.last.url.queryParameters, <String, String>{
      'category': 'roles',
    });
  });

  testWidgets('sans le droit, le journal reste fermé', (
    WidgetTester tester,
  ) async {
    final FakeApi api = FakeApi(_server);
    await openApp(
      tester,
      api,
      AppRoutes.auditPath,
      permissions: const <String>{AppPermissions.rolesManage},
    );
    expect(api.calls, isNot(contains('GET /audit')));
  });

  test('chaque action listée a son texte dans les deux langues', () async {
    final String source = File(
      'lib/features/audit/presentation/audit_labels.dart',
    ).readAsStringSync();
    final Set<String> actions = <String>{
      for (final RegExpMatch m in RegExp(
        r"^\s+'([a-z_.]+)' =>",
        multiLine: true,
      ).allMatches(source))
        m[1]!,
    };
    expect(actions.length, greaterThan(50));
    for (final Locale locale in AppLocalizations.supportedLocales) {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        locale,
      );
      for (final String a in actions) {
        expect(
          AuditEntry(id: '1', action: a, at: DateTime(2026)).title(l10n),
          isNot(l10n.auditActOther),
          reason: a,
        );
      }
    }
  });
}
