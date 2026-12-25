import 'dart:typed_data';
import 'dart:ui' show Image;

import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';

abstract interface class PictureSampler {
  /// Average brightness of the picture under each module, row by row, from 0 (black) to 1.
  Future<Float32List> brightnessOf(Image picture, PictureLook look, {required int modules});
}
