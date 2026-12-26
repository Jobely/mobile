import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';

/// Cartes de même hauteur, trois par ligne ; moins si le texte est agrandi.
class AppCardGrid extends StatelessWidget {
  const AppCardGrid({required this.children, super.key});

  final List<Widget> children;

  static const int _perRow = 3;
  static const double _gap = AppSpacing.sm;

  /// Place du plus long mot d'un libellé, marges comprises.
  static const double _minWidth = 96;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final double cell = MediaQuery.textScalerOf(context).scale(_minWidth);
      final int fitting = ((box.maxWidth + _gap) / (cell + _gap)).floor();
      final int columns = math.max(
        1,
        math.min(math.min(_perRow, fitting), children.length),
      );
      return Column(
        children: <Widget>[
          for (int start = 0; start < children.length; start += columns)
            Padding(
              padding: EdgeInsets.only(top: start == 0 ? 0 : _gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = start; i < start + columns; i++) ...<Widget>[
                      if (i > start) const SizedBox(width: _gap),
                      Expanded(
                        child: i < children.length
                            ? children[i]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
