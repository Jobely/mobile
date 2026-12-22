import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/core/widgets/app_loader.dart';

/// Affiche chargement, erreur (réseau / accès refusé / générique), état vide
/// ou contenu à partir d'un `AsyncValue`. Évite de répéter ce schéma partout.
class AppAsyncView<T> extends StatelessWidget {
  const AppAsyncView({
    required this.value,
    required this.builder,
    this.onRetry,
    this.isEmpty,
    this.emptyBuilder,
    this.scaffoldStates = false,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final WidgetBuilder? emptyBuilder;

  /// À activer pour les pages plein écran (hors coque de navigation) : les états
  /// de chargement et d'erreur sont alors enveloppés dans un `Scaffold`.
  final bool scaffoldStates;

  @override
  Widget build(BuildContext context) {
    Widget wrap(Widget child) => scaffoldStates ? Scaffold(body: child) : child;
    return value.when(
      skipLoadingOnReload: true,
      loading: () => wrap(const AppLoader()),
      error: (Object error, StackTrace _) =>
          wrap(AppFailureView(error: error, onRetry: onRetry)),
      data: (T data) {
        if (emptyBuilder != null && (isEmpty?.call(data) ?? false)) {
          return emptyBuilder!(context);
        }
        return builder(context, data);
      },
    );
  }
}
