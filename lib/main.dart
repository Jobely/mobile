import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/app/api_overrides.dart';
import 'package:jobely/app/app.dart';
import 'package:jobely/core/network/api_config.dart';
import 'package:jobely/core/utils/document_sharer.dart';
import 'package:jobely/dev/demo/demo_overrides.dart';
import 'package:jobely/dev/dev_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(DocumentSharer.clear().catchError((Object _) {}));
  runApp(
    ProviderScope(
      // Mode démo : `flutter run --dart-define=JOBELY_DEMO=true` (debug seulement).
      // API : `flutter run --dart-define=JOBELY_API_URL=…`.
      overrides: DevConfig.isActive
          ? demoOverrides()
          : ApiConfig.isConfigured
          ? apiOverrides()
          : const <Override>[],
      child: const JobelyApp(),
    ),
  );
}
