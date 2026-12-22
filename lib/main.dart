import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/app/app.dart';
import 'package:jobely/dev/demo/demo_overrides.dart';
import 'package:jobely/dev/dev_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // Mode démo : `flutter run --dart-define=JOBELY_DEMO=true` (debug seulement).
      overrides: DevConfig.isActive ? demoOverrides() : const <Override>[],
      child: const JobelyApp(),
    ),
  );
}
