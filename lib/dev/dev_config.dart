import 'package:flutter/foundation.dart';

/// Mode de prévisualisation des écrans, sans API.
///
/// Activé uniquement en debug avec `--dart-define=JOBELY_DEMO=true`.
/// Constante de compilation : tout le code démo disparaît des builds release.
abstract final class DevConfig {
  static const bool _demoFlag = bool.fromEnvironment('JOBELY_DEMO');

  static const bool isActive = kDebugMode && _demoFlag;
}
