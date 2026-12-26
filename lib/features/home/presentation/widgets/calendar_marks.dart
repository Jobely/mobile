import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/features/home/domain/month_calendar.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';

extension HoursMarkStyle on HoursMark {
  Color color(BuildContext context) => switch (this) {
    HoursMark.filled => context.colors.primary,
    HoursMark.confirmed => context.semanticColors.success,
    HoursMark.correction => context.semanticColors.warning,
    HoursMark.disputed => context.colors.error,
  };

  String label(BuildContext context) => switch (this) {
    HoursMark.filled => context.l10n.calendarMarkFilled,
    HoursMark.confirmed => context.l10n.calendarMarkConfirmed,
    HoursMark.correction => context.l10n.calendarMarkCorrection,
    HoursMark.disputed => context.l10n.calendarMarkDisputed,
  };
}

/// Couleur propre aux premiers types de l'entreprise ; gris pour les suivants,
/// que l'on ne distinguerait plus à l'œil.
Color absenceColor(BuildContext context, String? type, List<LeaveType> types) {
  final int i = types.indexWhere((LeaveType t) => t.label == type);
  final List<Color> colors = context.semanticColors.absences;
  return i >= 0 && i < colors.length
      ? colors[i]
      : context.semanticColors.disabled;
}

/// Un point : rempli. Deux points : confirmé. Sinon un signe, pour que la
/// couleur ne soit jamais seule à porter le sens.
class HoursMarkView extends StatelessWidget {
  const HoursMarkView({required this.mark, this.color, super.key});

  final HoursMark mark;

  /// Remplace la couleur du signe, sur le jour choisi.
  final Color? color;

  static const double height = 13;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? mark.color(context);
    final Widget dot = Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return switch (mark) {
      HoursMark.filled => dot,
      HoursMark.confirmed => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[dot, dot],
      ),
      HoursMark.correction => Icon(Icons.edit_rounded, size: height, color: c),
      HoursMark.disputed => Icon(Icons.error_rounded, size: height, color: c),
    };
  }
}

class HolidayMark extends StatelessWidget {
  const HolidayMark({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.star_rounded,
    size: HoursMarkView.height,
    color: color ?? context.semanticColors.holiday,
  );
}

/// Cercle d'un jour : plein pour le jour choisi, teinté pour une absence
/// accordée, en pointillé pour une absence en attente.
class DayCircle extends StatelessWidget {
  const DayCircle({
    this.selected = false,
    this.absence,
    this.pending = false,
    this.child,
    super.key,
  });

  final bool selected;
  final Color? absence;
  final bool pending;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _CirclePainter(
      fill: selected
          ? context.colors.primary
          : pending
          ? null
          : absence?.withValues(alpha: 0.22),
      ring: absence,
      dashed: pending,
      inset: selected && absence != null ? 4 : 0,
    ),
    child: Center(child: child),
  );
}

class _CirclePainter extends CustomPainter {
  const _CirclePainter({
    required this.fill,
    required this.ring,
    required this.dashed,
    required this.inset,
  });

  final Color? fill;
  final Color? ring;
  final bool dashed;
  final double inset;

  static const double _stroke = 2;

  /// Cercle, allongé si la colonne est étroite : les signes restent dedans.
  static RRect _shape(Size size, double inset) {
    final Rect rect = (Offset.zero & size).deflate(inset);
    final double width = math.min(rect.width, rect.height);
    return RRect.fromRectAndRadius(
      Rect.fromCenter(center: rect.center, width: width, height: rect.height),
      Radius.circular(width / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (fill != null) {
      canvas.drawRRect(_shape(size, inset), Paint()..color = fill!);
    }
    if (ring == null) return;
    final Paint paint = Paint()
      ..color = ring!
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    final RRect shape = _shape(size, _stroke / 2);
    if (!dashed) {
      canvas.drawRRect(shape, paint);
      return;
    }
    for (final PathMetric m in (Path()..addRRect(shape)).computeMetrics()) {
      final double step = m.length / math.max(8, (m.length / 7).round());
      for (double at = 0; at < m.length; at += step) {
        canvas.drawPath(m.extractPath(at, at + step * 0.6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.fill != fill ||
      old.ring != ring ||
      old.dashed != dashed ||
      old.inset != inset;
}

/// Carte à liseré coloré, pour le détail d'un jour.
class DayCard extends StatelessWidget {
  const DayCard({
    required this.color,
    required this.title,
    required this.value,
    this.subtitle,
    this.badge,
    this.onTap,
    super.key,
  });

  final Color color;
  final String title;
  final String? subtitle;
  final String value;
  final Widget? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.lgAll,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(title, style: context.textStyles.titleMedium),
                ),
                AppSpacing.gapSm,
                Text(value, style: context.textStyles.labelLarge),
              ],
            ),
            // Le statut passe à la ligne si le texte est agrandi.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ?badge,
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
