import 'package:flutter/material.dart';
import 'package:jobely/core/constants/app_durations.dart';
import 'package:jobely/core/theme/app_colors.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Carte translucide flottante de l'écran de bienvenue (décorative).
/// L'animation est désactivée si le système demande de réduire les animations.
class WelcomeFloatingCard extends StatefulWidget {
  const WelcomeFloatingCard({
    required this.label,
    required this.value,
    this.width = 190,
    super.key,
  });

  final String label;
  final String value;
  final double width;

  static const double _travel = 12;

  @override
  State<WelcomeFloatingCard> createState() => _WelcomeFloatingCardState();
}

class _WelcomeFloatingCardState extends State<WelcomeFloatingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.floatingCard,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (BuildContext _, Widget? child) => Transform.translate(
        offset: Offset(0, -WelcomeFloatingCard._travel * _curve.value),
        child: child,
      ),
      child: MergeSemantics(
        child: Container(
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.label,
                style: context.textStyles.labelMedium?.copyWith(
                  color: AppColors.onInkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.value,
                style: context.textStyles.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
