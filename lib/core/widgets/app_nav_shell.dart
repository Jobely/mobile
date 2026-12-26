import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/navigation/nav_destinations.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Coque de navigation : barre d'onglets dépendant des permissions de la session.
class AppNavShell extends ConsumerWidget {
  const AppNavShell({required this.child, required this.location, super.key});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    final List<AppNavDestination> destinations = navDestinationsFor(
      session?.navProfile ?? NavProfile.employee,
      reviewsLeave: session?.can(AppPermissions.leaveReview) ?? false,
      // Inutile tant que l'accès est bloqué : le serveur refuserait tout.
      assistant:
          session != null &&
          !session.billingRestricted &&
          session.can(AppPermissions.aiUse),
    );

    int selected = 0;
    int bestLength = -1;
    for (int i = 0; i < destinations.length; i++) {
      final String path = destinations[i].path;
      if ((location == path || location.startsWith('$path/')) &&
          path.length > bestLength) {
        selected = i;
        bestLength = path.length;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (int i) => context.go(destinations[i].path),
        destinations: <NavigationDestination>[
          for (final AppNavDestination d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label(context.l10n),
            ),
        ],
      ),
    );
  }
}
