import 'dart:math';

import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// How much a dot shrinks when the picture is already exactly the right brightness.
const _maxBlend = 0.5;

/// Dot width as a fraction of one module, never below the scan safety setting. The dot's centre is
/// at [u] and [v], fractions of the code's width and height.
double dotScale(
  StampSettings settings, {
  required bool dark,
  required double brightness,
  required double u,
  required double v,
}) {
  final agreement = dark ? 1 - brightness : brightness;
  var scale = settings.dotSize * (1 - _maxBlend * agreement.clamp(0, 1));

  if (settings.spotlight) {
    final distance = sqrt(pow(u - 0.5, 2) + pow(v - 0.5, 2)) / (settings.spotSize / 2);
    final inside = 1 - _smoothstep(0.7, 1, distance);
    scale *= 1 - (1 - settings.spotDots) * inside;
  }
  return scale.clamp(settings.minDot, 1).toDouble();
}

/// Smooth 0 to 1 ramp between two edges.
double _smoothstep(double from, double to, double value) {
  final t = ((value - from) / (to - from)).clamp(0, 1);
  return (t * t * (3 - 2 * t)).toDouble();
}
