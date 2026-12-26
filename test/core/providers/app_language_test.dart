import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/core/providers/app_language.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

import '../../helpers/fake_api.dart';

void main() {
  void phone(WidgetTester tester, String language) =>
      tester.platformDispatcher.localesTestValue = <Locale>[Locale(language)];

  /// Répond comme le serveur : noms de départ dans la langue demandée.
  (ProviderContainer, List<http.Request>) app(WidgetTester tester) {
    final List<http.Request> requests = <http.Request>[];
    late final ProviderContainer container;
    final ApiClient client = ApiClient(
      baseUrl: Uri.parse('https://api.test'),
      tokens: MemoryTokenStore('r0'),
      readLanguage: () => container.read(appLanguageProvider),
      client: MockClient((http.Request r) async {
        requests.add(r);
        final bool en = r.headers['accept-language'] == 'en';
        return switch (r.url.path) {
          '/leave/types' => http.Response(
            '{"items":[{"id":"1","name":"${en ? 'Paid leave' : 'Conges'}",'
            '"needsApproval":true,"requiresBalance":true,"isPaid":true}]}',
            200,
          ),
          '/work-categories' => http.Response(
            '{"items":[{"id":"1","name":"${en ? 'General' : 'Base'}",'
            '"isActive":true}]}',
            200,
          ),
          '/leave/todo' => http.Response('{"toReview":0}', 200),
          _ => http.Response('{}', 404),
        };
      }),
    );
    container = ProviderContainer(overrides: apiOverrides(client: client));
    addTearDown(container.dispose);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    return (container, requests);
  }

  testWidgets('même règle que les écrans : anglais, sinon français', (
    WidgetTester tester,
  ) async {
    final (ProviderContainer container, _) = app(tester);
    phone(tester, 'de');
    expect(container.read(appLanguageProvider), 'fr');
    phone(tester, 'en');
    expect(container.read(appLanguageProvider), 'en');
    phone(tester, 'fr');
    expect(container.read(appLanguageProvider), 'fr');
  });

  testWidgets('changer la langue du téléphone relit les noms du serveur', (
    WidgetTester tester,
  ) async {
    final (ProviderContainer container, List<http.Request> requests) = app(
      tester,
    );
    phone(tester, 'fr');
    await container.read(apiClientProvider).openSession(FakeApi.session(1));
    container
      ..listen(leaveTypesProvider, (_, _) {})
      ..listen(workCategoriesProvider, (_, _) {})
      ..listen(leaveTodoProvider, (_, _) {});
    Future<List<String>> names() async => <String>[
      for (final LeaveType t in await container.read(leaveTypesProvider.future))
        t.label,
      for (final WorkCategory c in await container.read(
        workCategoriesProvider.future,
      ))
        c.name,
    ];
    expect(await names(), <String>['Conges', 'Base']);
    await container.read(leaveTodoProvider.future);
    expect(requests, hasLength(3));

    phone(tester, 'en');
    await tester.pump();
    expect(await names(), <String>['Paid leave', 'General']);
    await container.read(leaveTodoProvider.future);
    // Demandes, soldes et compteurs suivent, avec la même langue.
    expect(requests, hasLength(6));
    expect(
      requests.skip(3).map((http.Request r) => r.headers['accept-language']),
      everyElement('en'),
    );
  });

  testWidgets('sans langue connue, le français est demandé', (_) async {
    final FakeApi api = FakeApi((_) async => (200, <String, dynamic>{}));
    await api.client.public('GET', '/reference/countries');
    expect(api.requests.single.headers['accept-language'], 'fr');
  });
}
