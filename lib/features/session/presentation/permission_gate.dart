import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Affiche [child] uniquement si la session possède [permission].
/// Protection visuelle : le serveur vérifie toujours chaque opération.
class PermissionGate extends ConsumerWidget {
  const PermissionGate({
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
    super.key,
  });

  final String permission;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    return (session?.can(permission) ?? false) ? child : fallback;
  }
}

extension SessionPermissions on WidgetRef {
  /// Permission de la session, pour adapter l'affichage seulement.
  bool can(String permission) =>
      watch(sessionProvider)?.can(permission) ?? false;
}
