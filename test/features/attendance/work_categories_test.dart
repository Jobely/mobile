import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/theme/app_theme.dart';
import 'package:jobely/features/attendance/data/api_attendance_repository.dart';
import 'package:jobely/features/attendance/presentation/pages/work_categories_page.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';

import '../../helpers/fake_api.dart';

class _Server {
  final List<JsonMap> items = <JsonMap>[
    <String, dynamic>{'id': 'c0', 'name': 'Général', 'isActive': true},
  ];
  (int, JsonMap)? refusal;

  late final FakeApi api = FakeApi((http.Request r) async {
    if (r.url.path == '/auth/refresh') return (200, FakeApi.session(1));
    if (r.method != 'GET') {
      if (refusal != null) return refusal!;
      final JsonMap body = jsonDecode(r.body) as JsonMap;
      if (r.method == 'POST') {
        items.add(<String, dynamic>{'id': 'c1', 'isActive': true, ...body});
      } else {
        items
            .firstWhere((JsonMap c) => r.url.path.endsWith('/${c['id']}'))
            .addAll(body);
      }
    }
    return (200, <String, dynamic>{'items': items});
  });

  JsonMap sent(String method) => jsonDecode(
    api.requests.lastWhere((http.Request r) => r.method == method).body,
  ) as JsonMap;
}

Future<void> _open(WidgetTester tester, _Server server) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.workCategoriesPath,
    routes: <GoRoute>[
      GoRoute(
        path: AppRoutes.workCategoriesPath,
        builder: (_, _) => const WorkCategoriesPage(),
      ),
      GoRoute(
        path: AppRoutes.workCategoryPath,
        builder: (_, GoRouterState s) =>
            WorkCategoryPage(categoryId: s.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        attendanceRepositoryProvider.overrideWith(
          (Ref ref) => ApiAttendanceRepository(server.api.client),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('créer une activité, un nom déjà pris garde la saisie', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s);
    expect(find.text('Général'), findsOneWidget);
    await tester.tap(find.text('Ajouter une activité'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(s.api.calls, isNot(contains('POST /work-categories')));

    s.refusal = (409, <String, dynamic>{'code': 'work_category_name_taken'});
    await tester.enterText(find.byType(TextFormField), ' Livraison ');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Une activité porte déjà ce nom.'), findsOneWidget);

    s.refusal = null;
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(s.sent('POST'), <String, dynamic>{'name': 'Livraison'});
    expect(find.text('Livraison'), findsOneWidget);
    expect(find.text('Ajouter une activité'), findsOneWidget);
  });

  testWidgets('désactiver n\'envoie que ce réglage', (
    WidgetTester tester,
  ) async {
    final _Server s = _Server();
    await _open(tester, s);
    await tester.tap(find.text('Général'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    s.refusal = (409, <String, dynamic>{'code': 'last_work_category'});
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gardez au moins une'), findsOneWidget);
    s.refusal = null;
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(s.api.calls, contains('PATCH /work-categories/c0'));
    expect(s.sent('PATCH'), <String, dynamic>{'isActive': false});
    expect(find.text('Désactivée'), findsOneWidget);
  });
}
