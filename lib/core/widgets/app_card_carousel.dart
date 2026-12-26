import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Cartes à faire glisser : la suivante dépasse, pour montrer qu'il y a une
/// suite. Toutes prennent la hauteur de la plus grande, même en texte agrandi.
class AppCardCarousel extends StatefulWidget {
  const AppCardCarousel({required this.children, super.key});

  final List<Widget> children;

  @override
  State<AppCardCarousel> createState() => _AppCardCarouselState();
}

class _AppCardCarouselState extends State<AppCardCarousel> {
  static const double _gap = AppSpacing.md;
  static const double _maxCardWidth = 320;

  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int _current(double step) {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return 0;
    final ScrollPosition p = _scroll.position;
    // La dernière carte s'arrête au bord droit, avant son pas complet.
    if (p.maxScrollExtent > 0 && p.pixels >= p.maxScrollExtent - 1) {
      return widget.children.length - 1;
    }
    return (p.pixels / step).round().clamp(0, widget.children.length - 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final int count = widget.children.length;
      final double width = count == 1
          ? box.maxWidth
          : math.min(box.maxWidth * 0.86, _maxCardWidth);
      final double step = width + _gap;
      final bool slides = step * count - _gap > box.maxWidth;
      return Column(
        children: <Widget>[
          SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            // Les cartes glissent jusqu'au bord de l'écran.
            clipBehavior: Clip.none,
            physics: _SnapPhysics(step: step),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < count; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: _gap),
                    SizedBox(width: width, child: widget.children[i]),
                  ],
                ],
              ),
            ),
          ),
          if (slides) ...<Widget>[
            AppSpacing.gapMd,
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _scroll,
                builder: (BuildContext context, _) {
                  final int current = _current(step);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < count; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: i == current ? 20 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == current
                                ? context.colors.primary
                                : context.colors.outline,
                            borderRadius: AppRadius.pillAll,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// S'arrête toujours sur une carte entière.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.step, super.parent});

  final double step;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    double page = position.pixels / step;
    if (velocity.abs() > tolerance.velocity) page += velocity > 0 ? 0.5 : -0.5;
    final double target = (page.roundToDouble() * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
