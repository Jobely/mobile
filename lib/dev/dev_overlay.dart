import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/dev/dev_config.dart';

/// Bouton « DEV » flottant (mode démo uniquement) pour revenir à la galerie.
class DevOverlay extends ConsumerWidget {
  const DevOverlay({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!DevConfig.isActive) return child;
    return Stack(
      children: <Widget>[
        child,
        Positioned(
          top: MediaQuery.paddingOf(context).top + 4,
          right: 8,
          child: Material(
            color: Colors.black87,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () =>
                  ref.read(appRouterProvider).go(AppRoutes.devGalleryPath),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Text(
                  'DEV',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
