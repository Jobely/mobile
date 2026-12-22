import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/features/session/presentation/require_permission.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche « Accès non autorisé » sans la permission requise', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const RequirePermission(
        scaffold: true,
        permissions: <String>['reports.view'],
        child: Text('contenu protégé'),
      ),
      overrides: [sessionProvider.overrideWith(DemoSessionNotifier.new)],
    );

    expect(find.text('Accès non autorisé'), findsOneWidget);
    expect(find.text('Permission requise : reports.view'), findsOneWidget);
    expect(find.text('contenu protégé'), findsNothing);
  });

  testWidgets('affiche le contenu quand la permission est accordée', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const RequirePermission(
        scaffold: true,
        permissions: <String>['attendance.submit'],
        child: Text('contenu protégé'),
      ),
      overrides: [sessionProvider.overrideWith(DemoSessionNotifier.new)],
    );

    expect(find.text('contenu protégé'), findsOneWidget);
  });
}
