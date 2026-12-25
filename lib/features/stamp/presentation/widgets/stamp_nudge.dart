import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Presses its child down for a moment, like a stamp, whenever a choice changes the design. Sliders
/// and typing change it continuously, so they do not.
class StampNudge extends StatefulWidget {
  const StampNudge({required this.child, super.key});

  final Widget child;

  @override
  State<StampNudge> createState() => _StampNudgeState();
}

class _StampNudgeState extends State<StampNudge> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  /// How far down it is: all the way at three tenths of the time.
  late final Animation<double> _depth = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 3),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 7),
  ]).chain(CurveTween(curve: Curves.easeOut)).animate(_controller);

  static Object _choices(StudioState state) {
    final s = state.settings;
    return (s.picture, s.shape, s.ink, s.paper, s.frame, s.detail, s.spotlight);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StudioBloc, StudioState>(
      listenWhen: (before, now) => _choices(before) != _choices(now),
      listener: (context, _) {
        if (!AppMotion.isReduced(context)) _controller.forward(from: 0);
      },
      child: AnimatedBuilder(
        animation: _depth,
        child: widget.child,
        builder: (context, child) => Transform.rotate(
          angle: -0.4 * pi / 180 * _depth.value,
          child: Transform.scale(scale: 1 - 0.018 * _depth.value, child: child),
        ),
      ),
    );
  }
}
