import 'dart:typed_data';
import 'dart:ui';

import 'package:qr_stamp/core/graphics/draw_image.dart';

/// A PNG file of a picture drawn by the test.
Future<Uint8List> pictureFile(
  int width,
  int height, [
  void Function(Canvas canvas) draw = _paintRed,
]) async {
  final image = await drawImage(width, height, draw);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void _paintRed(Canvas canvas) => canvas.drawColor(const Color(0xFFFF0000), BlendMode.src);

/// The colour of one pixel, as 0xAARRGGBB.
Future<int> pixelOf(Image image, int x, int y) async {
  final bytes = await image.toByteData();
  final rgba = bytes!.getUint32((y * image.width + x) * 4);
  return (rgba >> 8) | (rgba & 0xFF) << 24;
}
