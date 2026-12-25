import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

/// The measurements of one dot, ready to draw.
class DotOutline {
  factory DotOutline(DotShape shape, double size) {
    // Diamonds and sparks are drawn wider so that every shape covers about the same area.
    final stretch = switch (shape) {
      DotShape.circle => 1.0,
      DotShape.square => 0.9,
      DotShape.diamond => 1.25,
      DotShape.spark => 1.6,
    };
    return DotOutline._(size / 2 * stretch);
  }

  const DotOutline._(this.reach);

  /// Distance from the centre to the furthest point.
  final double reach;

  double get cornerRadius => reach * 0.3;

  /// How far a spark's sides bow towards its centre: 0 is needle thin, half the reach is a diamond.
  double get waist => reach * 0.25;
}
