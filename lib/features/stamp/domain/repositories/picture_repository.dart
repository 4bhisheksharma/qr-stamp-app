import 'dart:ui' show Image;

import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';

abstract interface class PictureRepository {
  Future<Image> load(StampPicture picture);
}
