import 'dart:ui' show Canvas, Color, Image, Path;

import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';

abstract interface class StampRenderer {
  /// Prepares what every stamp needs. Call it once, before anything is drawn.
  Future<void> load();

  /// Draws in scene units. Scale the canvas first to choose a size.
  void paint(Canvas canvas, StampArtwork artwork);

  /// The shape of the paper itself, holes included, in scene units.
  Path outline(StampArtwork artwork);

  /// A tiny, very blurred copy of the picture as it looks on the stamp. Enlarged, it is a soft wash
  /// of the stamp's own colours.
  Image wash(StampArtwork artwork);

  /// Draws at [scale] pixels per scene unit, on [backdrop] or on nothing.
  Future<Image> toImage(StampArtwork artwork, {required double scale, Color? backdrop});
}
