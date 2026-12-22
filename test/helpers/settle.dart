import 'package:flutter_test/flutter_test.dart';

/// Laisse passer la latence simulée des dépôts démo puis stabilise l'écran.
Future<void> settleDemo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
