import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:qr_stamp/core/graphics/draw_image.dart';
import 'package:qr_stamp/features/stamp/data/picture_painting.dart';
import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';
import 'package:qr_stamp/features/stamp/domain/services/picture_sampler.dart';

class CanvasPictureSampler implements PictureSampler {
  /// Side of the square the picture is measured at, in pixels.
  static const _side = 512;

  Object? _placed;
  late Uint8List _pixels;

  @override
  Future<Float32List> brightnessOf(Image picture, PictureLook look, {required int modules}) async =>
      averageBrightness(await _place(picture, look), _side, look.toneMatrix, modules);

  /// The placed picture before its tone is changed, so the tone sliders can reuse it.
  Future<Uint8List> _place(Image picture, PictureLook look) async {
    final placement = (picture, look.zoom, look.panX, look.panY);
    if (placement == _placed) return _pixels;

    final image = await drawImage(
      _side,
      _side,
      (canvas) => paintPicture(
        canvas,
        picture,
        look,
        Offset.zero & const Size.square(_side + 0.0),
        toned: false,
      ),
    );
    final bytes = await image.toByteData();
    image.dispose();
    _pixels = bytes!.buffer.asUint8List();
    _placed = placement;
    return _pixels;
  }
}

/// Average brightness under each module after [tone] is applied to the RGBA [pixels] of a square.
Float32List averageBrightness(Uint8List pixels, int side, List<double> tone, int modules) {
  final averages = Float32List(modules * modules);
  int edge(int index) => min(side, (index * side / modules).round());
  int channel(int row, int red, int green, int blue) =>
      (tone[row] * red + tone[row + 1] * green + tone[row + 2] * blue + tone[row + 4])
          .clamp(0, 255)
          .round();

  for (var row = 0; row < modules; row++) {
    for (var col = 0; col < modules; col++) {
      var total = 0.0;
      var count = 0;
      for (var y = edge(row); y < edge(row + 1); y++) {
        for (var x = edge(col); x < edge(col + 1); x++) {
          final index = (y * side + x) * 4;
          final red = pixels[index];
          final green = pixels[index + 1];
          final blue = pixels[index + 2];
          total += PictureLook.luma(
            channel(0, red, green, blue),
            channel(5, red, green, blue),
            channel(10, red, green, blue),
          );
          count++;
        }
      }
      averages[row * modules + col] = total / count / 255;
    }
  }
  return averages;
}
