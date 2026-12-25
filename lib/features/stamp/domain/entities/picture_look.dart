import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// How the picture behind the dots is placed and coloured.
class PictureLook extends Equatable {
  PictureLook.of(StampSettings settings)
    : zoom = settings.zoom,
      panX = settings.panX,
      panY = settings.panY,
      brightness = settings.brightness,
      contrast = settings.contrast,
      saturation = settings.saturation;

  final double zoom;
  final double panX;
  final double panY;
  final double brightness;
  final double contrast;
  final double saturation;

  // How much each colour adds to perceived brightness.
  static const _red = 0.299;
  static const _green = 0.587;
  static const _blue = 0.114;

  static double luma(num red, num green, num blue) => _red * red + _green * green + _blue * blue;

  /// Where to draw a picture of this size so that it fills a square, then zoomed and moved.
  ({double left, double top, double width, double height}) placeIn(
    double side, {
    required int pictureWidth,
    required int pictureHeight,
  }) {
    final cover = max(side / pictureWidth, side / pictureHeight) * zoom;
    final width = pictureWidth * cover;
    final height = pictureHeight * cover;
    // Far enough to bring any edge of the picture into view, however much it is zoomed.
    double reach(double size) => max(side, size - side) / 2;
    return (
      left: (side - width) / 2 + panX * reach(width),
      top: (side - height) / 2 + panY * reach(height),
      width: width,
      height: height,
    );
  }

  /// Brightness, contrast and colour as one 4x5 colour matrix, for channels from 0 to 255.
  List<double> get toneMatrix {
    final gain = brightness * contrast;
    final offset = 128 - 128 * contrast;
    // Each channel keeps `saturation` of itself and takes the rest from the grey.
    List<double> row(int own) => [
      for (final (index, weight) in const [_red, _green, _blue].indexed)
        gain * (weight * (1 - saturation) + (index == own ? saturation : 0)),
      0,
      offset,
    ];
    return [...row(0), ...row(1), ...row(2), 0, 0, 0, 1, 0];
  }

  @override
  List<Object?> get props => [zoom, panX, panY, brightness, contrast, saturation];
}
