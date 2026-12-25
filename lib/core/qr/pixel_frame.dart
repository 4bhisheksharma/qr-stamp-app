import 'dart:isolate';
import 'dart:ui';

import 'package:qr_stamp/core/qr/qr_reader.dart';

/// The pixels of an image, ready to be handed to another isolate and looked at there, once.
class PixelFrame {
  const PixelFrame._(this._rgba, this._width, this._height);

  final TransferableTypedData _rgba;
  final int _width;
  final int _height;

  /// Copies the pixels out and lets go of the image.
  static Future<PixelFrame> take(Image image) async {
    final bytes = await image.toByteData();
    final frame = PixelFrame._(TransferableTypedData.fromList([bytes!]), image.width, image.height);
    image.dispose();
    return frame;
  }

  /// The text of the QR code in it, or null. See [readQr].
  String? read({bool thorough = false}) =>
      readQr(_rgba.materialize().asUint8List(), _width, _height, thorough: thorough);
}
