import 'dart:ui';

import 'package:qr_stamp/features/stamp/data/sample_pictures.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';

class SamplePictureRepository implements PictureRepository {
  final _samples = <SamplePicture, Future<Image>>{};

  @override
  Future<Image> load(StampPicture picture) => switch (picture) {
    SampleStampPicture(:final sample) => _load(sample),
    // People cannot add their own pictures yet, so a design that asks for one gets a sample.
    OwnStampPicture() => _load(SamplePicture.values.first),
  };

  Future<Image> _load(SamplePicture sample) => _samples[sample] ??= drawSample(sample);
}
