import 'dart:ui' show Image;

import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';

/// What came of a design: a stamp, or the reason there is none.
sealed class StampResult {
  const StampResult();
}

/// Everything needed to draw a stamp at any size.
final class StampArtwork extends StampResult {
  const StampArtwork({
    required this.link,
    required this.scene,
    required this.picture,
    required this.look,
  });

  /// The text in the code.
  final String link;
  final StampScene scene;
  final Image picture;
  final PictureLook look;
}

/// There is no text to put in a code.
final class StampWithoutLink extends StampResult {
  const StampWithoutLink();
}

/// The text does not fit in any QR code.
final class StampLinkTooLong extends StampResult {
  const StampLinkTooLong();
}
