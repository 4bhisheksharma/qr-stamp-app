import 'dart:ui';

import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';
import 'package:qr_stamp/features/stamp/data/sample_pictures.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';

/// The sample pictures, drawn when first needed, and the person's own.
class StampPictureRepository implements PictureRepository {
  StampPictureRepository(this._own);

  final OwnPictureRepository _own;
  final _samples = <SamplePicture, Future<Image>>{};

  @override
  Future<Image> load(StampPicture picture) => switch (picture) {
    SampleStampPicture(:final sample) => _load(sample),
    OwnStampPicture(:final id) => _loadOwn(id),
  };

  Future<Image> _load(SamplePicture sample) => _samples[sample] ??= drawSample(sample);

  Future<Image> _loadOwn(String id) async {
    for (final picture in _own.pictures) {
      if (picture.id == id) return picture.image;
    }
    // It was removed a moment ago, and the design is about to follow.
    return _load(SamplePicture.values.first);
  }
}
