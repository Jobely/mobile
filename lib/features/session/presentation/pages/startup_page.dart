import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

final FutureProvider<AppSession?> startupSessionProvider =
    FutureProvider.autoDispose<AppSession?>(
      (Ref ref) => ref.read(authRepositoryProvider).restoreSession(),
      retry: noRetry,
    );

/// Ouverture de l'application : reprend la session conservée sur l'appareil.
/// Hors ligne, la session est gardée et l'utilisateur peut réessayer.
class StartupPage extends ConsumerWidget {
  const StartupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<AppSession?>>(startupSessionProvider, (
      AsyncValue<AppSession?>? _,
      AsyncValue<AppSession?> next,
    ) {
      if (next.isLoading || next.hasError) return;
      final AppSession? session = next.value;
      if (session == null) {
        context.go(AppRoutes.welcomePath);
        return;
      }
      ref.read(sessionProvider.notifier).signedIn(session);
      context.go(AppRoutes.homePath);
    });
    final AsyncValue<AppSession?> state = ref.watch(startupSessionProvider);
    return Scaffold(
      body: state.hasError && !state.isLoading
          ? AppFailureView(
              error: state.error!,
              onRetry: () => ref.invalidate(startupSessionProvider),
            )
          : const AppLoader(),
    );
  }
}
