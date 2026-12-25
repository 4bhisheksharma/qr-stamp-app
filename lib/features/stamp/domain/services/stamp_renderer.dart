import 'dart:ui' show Canvas, Color, Image;

import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';

abstract interface class StampRenderer {
  /// Prepares what every stamp needs. Call it once, before anything is drawn.
  Future<void> load();

  /// Draws in scene units. Scale the canvas first to choose a size.
  void paint(Canvas canvas, StampArtwork artwork);

  /// Draws at [scale] pixels per scene unit, on [backdrop] or on nothing.
  Future<Image> toImage(StampArtwork artwork, {required double scale, Color? backdrop});
}
