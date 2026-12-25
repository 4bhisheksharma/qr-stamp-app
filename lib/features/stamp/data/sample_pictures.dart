import 'dart:math';
import 'dart:ui';

import 'package:qr_stamp/features/stamp/data/picture_painting.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

/// The pictures were designed on a square of this size.
const double _design = 512;

/// Pixels along one side, sharp enough for the largest download.
const _pixels = 1024;

Future<Image> drawSample(SamplePicture sample) => drawImage(_pixels, _pixels, (canvas) {
  canvas.scale(_pixels / _design);
  switch (sample) {
    case SamplePicture.dunes:
      _drawDunes(canvas);
    case SamplePicture.bloom:
      _drawBloom(canvas);
    case SamplePicture.tide:
      _drawTide(canvas);
  }
});

const _everything = Rect.fromLTWH(0, 0, _design, _design);

Paint _fill(int color) => Paint()..color = Color(color);

void _disc(Canvas canvas, double x, double y, double radius, int color) =>
    canvas.drawCircle(Offset(x, y), radius, _fill(color));

Paint _verticalFade(double top, double bottom, List<(double, int)> stops) =>
    Paint()
      ..shader = Gradient.linear(
        Offset(0, top),
        Offset(0, bottom),
        [for (final (_, color) in stops) Color(color)],
        [for (final (position, _) in stops) position],
      );

/// Fills everything below a smooth line through evenly spaced heights.
void _hill(Canvas canvas, List<double> heights, Paint paint) {
  final step = _design / (heights.length - 1);
  final path = Path()..moveTo(0, heights.first);
  for (var i = 1; i < heights.length; i++) {
    final middle = (i - 0.5) * step;
    path.cubicTo(middle, heights[i - 1], middle, heights[i], i * step, heights[i]);
  }
  path
    ..lineTo(_design, _design)
    ..lineTo(0, _design)
    ..close();
  canvas.drawPath(path, paint);
}

/// Layered sand dunes under a low sun.
void _drawDunes(Canvas canvas) {
  canvas.drawRect(
    _everything,
    _verticalFade(0, 330, const [(0, 0xFF6FA3C7), (0.55, 0xFFF3C9AE), (1, 0xFFFBE3C4)]),
  );
  _disc(canvas, 330, 176, 74, 0xFFFFF3D6);
  _disc(canvas, 330, 176, 58, 0xFFF58A5B);

  const layers = <(List<double>, int, int)>[
    ([262, 236, 280, 246, 270], 0xFFE9A98F, 0xFFD98C78),
    ([330, 300, 268, 318, 292], 0xFFD9785F, 0xFFB9564F),
    ([352, 392, 338, 352, 396], 0xFFA8475A, 0xFF7D3352),
    ([452, 410, 436, 402, 428], 0xFF553055, 0xFF33234A),
  ];
  for (final (heights, from, to) in layers) {
    final fade = _verticalFade(heights.reduce(min), heights.reduce(max) + 90, [(0, from), (1, to)]);
    _hill(canvas, heights, fade);
  }
}

/// One large flower with overlapping translucent petals.
void _drawBloom(Canvas canvas) {
  canvas.drawRect(_everything, _verticalFade(0, _design, const [(0, 0xFFDFEEE6), (1, 0xFFA9D0C3)]));

  void petals(double length, double width, double turn, int color) {
    const count = 8;
    final petal = Path()
      ..cubicTo(-width, -length * 0.45, -width * 0.7, -length, 0, -length)
      ..cubicTo(width * 0.7, -length, width, -length * 0.45, 0, 0);
    for (var i = 0; i < count; i++) {
      canvas
        ..save()
        ..translate(256, 256)
        ..rotate(turn + i / count * pi * 2)
        ..drawPath(petal, _fill(color))
        ..restore();
    }
  }

  petals(262, 104, 0.39, 0xFF2F7F6F);
  petals(232, 112, 0, 0xFFF29BAB);
  petals(184, 88, 0.39, 0xE0DE4A6E);
  petals(126, 62, 0, 0xE09E2254);
  _disc(canvas, 256, 256, 44, 0xFFF7C95C);
  for (var i = 0; i < 24; i++) {
    final angle = i * 2.4;
    final radius = 6 + i * 1.35;
    _disc(canvas, 256 + cos(angle) * radius, 256 + sin(angle) * radius, 3, 0xFFB8702A);
  }
}

/// Overlapping waves beneath a pale moon.
void _drawTide(Canvas canvas) {
  canvas.drawRect(_everything, _verticalFade(0, 300, const [(0, 0xFF1D3B66), (1, 0xFF7FB4C9)]));
  _disc(canvas, 172, 146, 92, 0x2EFFFFFF);
  _disc(canvas, 172, 146, 66, 0xFFFBF3DF);

  const waves = <(List<double>, int)>[
    ([250, 216, 262, 226, 256, 222], 0xFFBFE3E0),
    ([286, 312, 268, 306, 272, 300], 0xFF5FB6B8),
    ([356, 322, 362, 326, 358, 330], 0xFF2B8A9C),
    ([392, 420, 382, 416, 380, 412], 0xFF1F5F86),
    ([462, 436, 468, 438, 466, 440], 0xFF1B3A63),
  ];
  for (final (heights, color) in waves) {
    // A line of foam along the top of each wave.
    _hill(canvas, [for (final height in heights) height - 7], _fill(0xFFF2FBF8));
    _hill(canvas, heights, _fill(color));
  }
}
