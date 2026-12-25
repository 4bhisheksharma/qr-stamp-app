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
///
/// This visits every pixel for every step of a slider. So it works with whole numbers, in steps of
/// 1/65536, and spells out what would otherwise be small helpers. Those make it many times slower.
Float32List averageBrightness(Uint8List pixels, int side, List<double> tone, int modules) {
  int whole(double value) => (value * 65536).round();
  final (rr, rg, rb, r0) = (whole(tone[0]), whole(tone[1]), whole(tone[2]), whole(tone[4] + 0.5));
  final (gr, gg, gb, g0) = (whole(tone[5]), whole(tone[6]), whole(tone[7]), whole(tone[9] + 0.5));
  final (br, bg, bb, b0) = (
    whole(tone[10]),
    whole(tone[11]),
    whole(tone[12]),
    whole(tone[14] + 0.5),
  );
  final edges = [for (var i = 0; i <= modules; i++) min(side, (i * side / modules).round())];

  final averages = Float32List(modules * modules);
  for (var row = 0; row < modules; row++) {
    for (var col = 0; col < modules; col++) {
      final left = edges[col];
      final right = edges[col + 1];
      // Whole numbers per channel, as a screen would show them.
      var red = 0;
      var green = 0;
      var blue = 0;
      for (var y = edges[row]; y < edges[row + 1]; y++) {
        var index = (y * side + left) * 4;
        for (var x = left; x < right; x++, index += 4) {
          final r = pixels[index];
          final g = pixels[index + 1];
          final b = pixels[index + 2];
          final newRed = (rr * r + rg * g + rb * b + r0) >> 16;
          final newGreen = (gr * r + gg * g + gb * b + g0) >> 16;
          final newBlue = (br * r + bg * g + bb * b + b0) >> 16;
          red += newRed < 0 ? 0 : (newRed > 255 ? 255 : newRed);
          green += newGreen < 0 ? 0 : (newGreen > 255 ? 255 : newGreen);
          blue += newBlue < 0 ? 0 : (newBlue > 255 ? 255 : newBlue);
        }
      }
      final count = (right - left) * (edges[row + 1] - edges[row]);
      averages[row * modules + col] = PictureLook.luma(red, green, blue) / count / 255;
    }
  }
  return averages;
}
