import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/widgets/app_failure_view.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Protège un écran : sans la permission, affiche l'écran « Accès non autorisé »
/// (écran 45). Protection visuelle uniquement : le serveur refuse aussi l'appel.
class RequirePermission extends ConsumerWidget {
  const RequirePermission({
    required this.permissions,
    required this.child,
    this.scaffold = false,
    super.key,
  });

  /// Une seule de ces permissions suffit.
  final List<String> permissions;
  final Widget child;

  /// À activer pour les écrans hors coque de navigation.
  final bool scaffold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    final bool allowed =
        session != null && permissions.any(session.permissions.contains);
    if (allowed) return child;
    final Widget denied = AppFailureView(
      error: AppFailure(
        AppFailureType.forbidden,
        permission: permissions.first,
      ),
    );
    return scaffold ? Scaffold(body: denied) : denied;
  }
}
