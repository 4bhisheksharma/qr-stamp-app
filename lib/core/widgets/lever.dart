import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/motion/springy.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// A lever that swings down when pulled and springs back. It is as tall as the space it is given,
/// and silent, because what it starts has a sound of its own.
class Lever extends StatefulWidget {
  const Lever({required this.label, required this.onPulled, super.key});

  /// Fits the longest label, so the lever stays put when the label changes.
  static const double width = 92;

  final String label;

  /// Null when it cannot be pulled.
  final VoidCallback? onPulled;

  @override
  State<Lever> createState() => _LeverState();
}

class _LeverState extends State<Lever> with SingleTickerProviderStateMixin {
  static const double _trackWidth = 54;
  static const double _ballTop = 10;

  /// How far above its resting place the ball springs on the way back.
  static const double _overshoot = 5;

  late final _pull = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  /// How far down the ball is, where 0 is at rest and 1 is all the way.
  late final _down = _pull.drive(
    TweenSequence([
      TweenSequenceItem(tween: _swing(0, 1), weight: 40),
      TweenSequenceItem(tween: ConstantTween(1), weight: 10),
      TweenSequenceItem(tween: _swing(1, 0), weight: 35),
      TweenSequenceItem(tween: ConstantTween(0), weight: 15),
    ]),
  );
  late final _above = _pull.drive(
    TweenSequence([
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 50),
      TweenSequenceItem(tween: _swing(0, _overshoot), weight: 35),
      TweenSequenceItem(tween: _swing(_overshoot, 0), weight: 15),
    ]),
  );

  static Animatable<double> _swing(double from, double to) =>
      Tween(begin: from, end: to).chain(CurveTween(curve: const Cubic(0.4, 0, 0.3, 1)));

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onPulled = widget.onPulled;
    return SizedBox(
      width: Lever.width,
      child: Pressable(
        onPressed: onPulled == null
            ? null
            : () {
                if (!AppMotion.isReduced(context)) _pull.forward(from: 0);
                onPulled();
              },
        builder: (context, state) => Semantics(
          button: true,
          label: widget.label,
          excludeSemantics: true,
          child: ControlOutline(
            color: state.isFocused ? AppColors.focus : null,
            radius: 10,
            child: Column(
              spacing: 8,
              children: [
                Expanded(
                  child: SizedBox(
                    width: _trackWidth,
                    child: CustomPaint(
                      painter: const _TrackPainter(),
                      child: LayoutBuilder(
                        builder: (context, track) {
                          final reach = max(0, track.maxHeight - _Ball.size - _ballTop * 2);
                          return AnimatedBuilder(
                            animation: _pull,
                            builder: (context, ball) => Align(
                              alignment: Alignment.topCenter,
                              child: Transform.translate(
                                offset: Offset(0, _ballTop + reach * _down.value - _above.value),
                                child: ball,
                              ),
                            ),
                            child: Springy(
                              lift: state.isHeld && onPulled != null ? -4 : 0,
                              child: const _Ball(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                _Plate(widget.label, isEnabled: onPulled != null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ball extends StatelessWidget {
  const _Ball();

  static const double size = 46;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // Lit from the top left.
          gradient: RadialGradient(
            center: Alignment(-0.32, -0.44),
            radius: 0.98,
            colors: [
              Color(0xFFFFC9BF),
              Color(0xFFFFC9BF),
              Color(0xFFF0604D),
              AppColors.tomato,
              Color(0xFF831A10),
            ],
            stops: [0, 0.07, 0.22, 0.6, 1],
          ),
          boxShadow: [BoxShadow(color: Color(0x73000000), offset: Offset(0, 5), blurRadius: 5.2)],
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate(this.label, {required this.isEnabled});

  final String label;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      decoration: BoxDecoration(
        color: isEnabled ? AppColors.tomato : const Color(0xFF6D655F),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: AppTextStyles.button.copyWith(color: const Color(0xFFFFFFFF), height: 1.2),
      ),
    );
  }
}

/// A chrome plate with a slot down the middle.
class _TrackPainter extends CustomPainter {
  const _TrackPainter();

  /// Slightly past straight across, so the shine slants.
  static const _slant = 10 * pi / 180;
  static const _slotWidth = 12.0;
  static const _slotMargin = 13.0;

  @override
  void paint(Canvas canvas, Size size) {
    final plate = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12));
    final direction = Offset(cos(_slant), sin(_slant));
    final reach = (size.width * direction.dx + size.height * direction.dy) / 2;
    final center = size.center(Offset.zero);
    const shadow = BoxShadow(color: Color(0x59000000), blurRadius: 3.4);
    canvas
      ..drawRRect(plate.shift(const Offset(0, 2)), shadow.toPaint())
      ..drawRRect(
        plate,
        Paint()
          ..shader = ui.Gradient.linear(
            center - direction * reach,
            center + direction * reach,
            const [Color(0xFFFAFBF9), Color(0xFFA7ADA6), Color(0xFFE6E9E4), Color(0xFF8B918A)],
            const [0, 0.45, 0.6, 1],
          ),
      )
      ..drawRect(
        Rect.fromCenter(
          center: center,
          width: _slotWidth,
          height: max(0, size.height - _slotMargin * 2),
        ),
        Paint()..color = AppColors.soot,
      );
  }

  @override
  bool shouldRepaint(_TrackPainter old) => false;
}
