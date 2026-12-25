import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';

/// Grows, shrinks and moves its child as if it were on a spring.
class Springy extends StatelessWidget {
  const Springy({required this.child, this.scale = 1, this.lift = 0, super.key});

  final double scale;

  /// How far it is raised, in logical pixels.
  final double lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.duration(context, const Duration(milliseconds: 200)),
      curve: AppMotion.spring,
      transformAlignment: Alignment.center,
      transform: Matrix4.translationValues(0, -lift, 0)..scaleByDouble(scale, scale, 1, 1),
      child: child,
    );
  }
}
