import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/dev/demo/demo_settings.dart';

/// Base des dépôts fictifs (mode démo uniquement) : latence réaliste et
/// simulation d'erreurs réseau / accès refusé pilotées depuis la galerie.
abstract class DemoBase {
  DemoBase(this.ref);

  final Ref ref;

  DemoSettings get settings => ref.read(demoSettingsProvider);

  Future<T> simulate<T>(
    T Function() build, {
    String? permission,
    Duration delay = const Duration(milliseconds: 350),
  }) async {
    await Future<void>.delayed(delay);
    if (settings.failNetwork) {
      throw const AppFailure(AppFailureType.network);
    }
    if (settings.forbidden && permission != null) {
      throw AppFailure(AppFailureType.forbidden, permission: permission);
    }
    return build();
  }

  static DateTime get today {
    final DateTime n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static DateTime get monday =>
      today.subtract(Duration(days: today.weekday - 1));
}
