import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';

/// How a button's icon moves while the button is held.
enum IconMotion {
  /// Leans to the left.
  back,

  /// Leans to the right.
  forward,

  /// Turns a quarter backwards.
  spin,

  /// Rattles from side to side once.
  shake;

  /// Where the icon is at a moment from 0 to 1.
  ({double dx, double degrees}) at(double t) => switch (this) {
    back => (dx: -2 * t, degrees: -12 * t),
    forward => (dx: 2 * t, degrees: 12 * t),
    spin => (dx: 0, degrees: -90 * t),
    // Out to one side, across to the other, and back.
    shake => (dx: -2 * sin(t * pi * 2), degrees: -8 * sin(t * pi * 2)),
  };
}

class MovingIcon extends StatefulWidget {
  const MovingIcon({required this.motion, required this.isHeld, required this.child, super.key});

  final IconMotion motion;
  final bool isHeld;
  final Widget child;

  @override
  State<MovingIcon> createState() => _MovingIconState();
}

class _MovingIconState extends State<MovingIcon> with SingleTickerProviderStateMixin {
  bool get _isShake => widget.motion == IconMotion.shake;

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _isShake ? 320 : 260),
  );
  late final _position = CurvedAnimation(
    parent: _controller,
    curve: _isShake ? Curves.easeInOut : AppMotion.spring,
  );

  @override
  void didUpdateWidget(MovingIcon old) {
    super.didUpdateWidget(old);
    if (widget.isHeld == old.isHeld || AppMotion.isReduced(context)) return;
    if (widget.isHeld) {
      _controller.forward(from: _isShake ? 0 : null);
    } else if (!_isShake) {
      // Finishes the move first, so that a quick tap can be seen too.
      unawaited(
        _controller.forward().then((_) {
          if (!widget.isHeld) _controller.reverse();
        }),
      );
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _position,
      child: widget.child,
      builder: (context, child) {
        final (:dx, :degrees) = widget.motion.at(_position.value);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(angle: degrees * pi / 180, child: child),
        );
      },
    );
  }
}
