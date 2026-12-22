import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base commune des actions asynchrones d'écran (envoi de formulaire, etc.) :
/// expose chargement et erreur via [AsyncValue]. Retourne `null` en cas d'échec.
abstract class AsyncActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<T?> run<T>(Future<T> Function() action) async {
    state = const AsyncLoading<void>();
    T? result;
    state = await AsyncValue.guard<void>(() async {
      result = await action();
    });
    return state.hasError ? null : result;
  }
}
