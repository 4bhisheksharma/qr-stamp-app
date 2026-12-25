import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:qr_stamp/core/graphics/draw_image.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';

/// Opens a picture file, no larger than [maxSide] pixels a side. See-through parts turn white, so
/// that their brightness reads correctly. Throws [UnreadablePicture] when it cannot be opened.
Future<Image> decodePicture(Uint8List file, {required int maxSide}) async {
  // Opened at up to twice the size, because the last halving is what averages pixels smoothly.
  final opened = await _open(file, maxSide * 2);
  final shrink = min(1, maxSide / max(opened.width, opened.height));
  final width = max(1, (opened.width * shrink).round());
  final height = max(1, (opened.height * shrink).round());
  final picture = await drawImage(
    width,
    height,
    (canvas) => canvas
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..drawImageRect(
        opened,
        Offset.zero & Size(opened.width.toDouble(), opened.height.toDouble()),
        Offset.zero & Size(width.toDouble(), height.toDouble()),
        Paint()..filterQuality = FilterQuality.medium,
      ),
  );
  opened.dispose();
  return picture;
}

Future<Image> _open(Uint8List file, int maxSide) async {
  try {
    final codec = await instantiateImageCodecWithSize(
      await ImmutableBuffer.fromUint8List(file),
      getTargetSize: (width, height) {
        final shrink = maxSide / max(width, height);
        if (shrink >= 1) return const TargetImageSize();
        return TargetImageSize(
          width: max(1, (width * shrink).round()),
          height: max(1, (height * shrink).round()),
        );
      },
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  } on Exception {
    throw const UnreadablePicture();
  }
}
