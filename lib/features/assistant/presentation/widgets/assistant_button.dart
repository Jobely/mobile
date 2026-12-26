import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Place à laisser en bas de la page pour que le bouton ne cache rien.
const double assistantButtonSpace = 72;

/// Jobe est réservé aux responsables, et inutile tant que l'accès est bloqué.
bool showsAssistant(AppSession? session) =>
    session != null &&
    !session.billingRestricted &&
    session.can(AppPermissions.aiUse);

/// Ajoute le bouton flottant de Jobe au-dessus de [child].
class AssistantButtonOverlay extends ConsumerWidget {
  const AssistantButtonOverlay({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!showsAssistant(ref.watch(sessionProvider))) return child;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: child,
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.auto_awesome_outlined),
        label: Text(context.l10n.assistantTitle),
        tooltip: context.l10n.assistantOpen,
        onPressed: () => context.push(AppRoutes.assistantPath),
      ),
    );
  }
}
