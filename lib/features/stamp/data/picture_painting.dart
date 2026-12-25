import 'dart:ui';

import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';

/// Draws the picture so that it fills [box], a square. Where it has been moved out of the way, or
/// is see-through, white shows.
void paintPicture(Canvas canvas, Image picture, PictureLook look, Rect box, {bool toned = true}) {
  final (:left, :top, :width, :height) = look.placeIn(
    box.width,
    pictureWidth: picture.width,
    pictureHeight: picture.height,
  );
  canvas
    ..save()
    ..clipRect(box);
  if (toned) {
    canvas.saveLayer(box, Paint()..colorFilter = ColorFilter.matrix(look.toneMatrix));
  }
  canvas
    ..drawRect(box, Paint()..color = const Color(0xFFFFFFFF))
    ..drawImageRect(
      picture,
      Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
      Rect.fromLTWH(box.left + left, box.top + top, width, height),
      Paint()..filterQuality = FilterQuality.medium,
    );
  if (toned) canvas.restore();
  canvas.restore();
}

/// Draws at an exact number of pixels.
Future<Image> drawImage(int width, int height, void Function(Canvas canvas) draw) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder));
  final drawing = recorder.endRecording();
  final image = await drawing.toImage(width, height);
  drawing.dispose();
  return image;
}
