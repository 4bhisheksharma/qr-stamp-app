import 'dart:ui';

/// Draws at an exact number of pixels.
Future<Image> drawImage(int width, int height, void Function(Canvas canvas) draw) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder));
  final drawing = recorder.endRecording();
  final image = await drawing.toImage(width, height);
  drawing.dispose();
  return image;
}
