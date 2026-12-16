import 'package:flutter_starter/core/theme/app_durations.dart';
import 'package:material_ui/material_ui.dart';

/// Fades [child] in once, optionally sliding or scaling it, during the
/// [start]-[end] part of [duration]. Give siblings staggered intervals for
/// a sequenced entrance. Shows the final state at once when the system asks
/// for reduced motion.
class AppEntrance extends StatelessWidget {
  const AppEntrance({
    required this.child,
    this.start = 0,
    this.end = 1,
    this.duration = AppDurations.entrance,
    this.slideFrom = Offset.zero,
    this.scaleFrom = 1,
    super.key,
  });

  final Widget child;

  /// Fractions of [duration] (0 to 1) between which this child animates.
  final double start;
  final double end;
  final Duration duration;

  /// Starting offset, as a fraction of the child's size.
  final Offset slideFrom;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: animate ? 0 : 1, end: 1),
      duration: duration,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: FractionalTranslation(
          translation: slideFrom * (1 - progress),
          child: Transform.scale(
            scale: scaleFrom + (1 - scaleFrom) * progress,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}
