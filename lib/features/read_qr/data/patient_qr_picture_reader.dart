import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:qr_stamp/core/graphics/draw_image.dart';
import 'package:qr_stamp/core/pictures/picture_decoder.dart';
import 'package:qr_stamp/core/qr/pixel_frame.dart';
import 'package:qr_stamp/features/read_qr/domain/services/qr_picture_reader.dart';

/// Looks at a picture in several sizes, most promising first, until it finds a code.
class PatientQrPictureReader implements QrPictureReader {
  const PatientQrPictureReader();

  /// Large enough to find a small code in a phone photo.
  static const _largest = 1800;

  /// A code can be found at one size and missed at another.
  static const _sides = [1000, 600, _largest, 1200, 800, 340];

  /// White space added around the picture, for codes that were cropped right to their edge.
  static const _margin = 0.08;

  @override
  Future<String?> read(Uint8List file) async {
    final picture = await decodePicture(file, maxSide: _largest);
    try {
      final longest = max(picture.width, picture.height);
      for (final scale in {for (final side in _sides) min(1.0, side / longest)}) {
        final frame = await PixelFrame.take(await _view(picture, scale));
        final text = await _readElsewhere(frame);
        if (text != null && text.isNotEmpty) return text;
      }
      return null;
    } finally {
      picture.dispose();
    }
  }

  /// Off the main isolate, so the screen stays smooth.
  static Future<String?> _readElsewhere(PixelFrame frame) =>
      Isolate.run(() => frame.read(thorough: true)?.trim());

  Future<Image> _view(Image picture, double scale) {
    final width = max(1, (picture.width * scale).round());
    final height = max(1, (picture.height * scale).round());
    final margin = (max(width, height) * _margin).round();
    return drawImage(
      width + margin * 2,
      height + margin * 2,
      (canvas) => canvas
        ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
        ..drawImageRect(
          picture,
          Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
          Rect.fromLTWH(margin.toDouble(), margin.toDouble(), width.toDouble(), height.toDouble()),
          Paint()..filterQuality = FilterQuality.medium,
        ),
    );
  }
}
