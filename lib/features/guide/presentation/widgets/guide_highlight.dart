import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';

/// Dims the whole screen except for one part, which gets a red outline.
class GuideHighlight extends StatelessWidget {
  const GuideHighlight({required this.lit, required this.duration, required this.curve, super.key});

  final Rect lit;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: RectTween(end: lit),
      duration: duration,
      curve: curve,
      builder: (context, lit, _) => CustomPaint(painter: _HighlightPainter(lit!)),
    );
  }
}

class _HighlightPainter extends CustomPainter {
  const _HighlightPainter(this.lit);

  static const _dim = Color(0x8C16191D);
  static const _radius = Radius.circular(10);
  static const double _line = 3;

  final Rect lit;

  @override
  void paint(Canvas canvas, Size size) {
    final part = RRect.fromRectAndRadius(lit, _radius);
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addRRect(part),
        Paint()..color = _dim,
      )
      ..drawDRRect(part, part.deflate(_line), Paint()..color = AppColors.tomato);
  }

  @override
  bool shouldRepaint(_HighlightPainter old) => old.lit != lit;
}
