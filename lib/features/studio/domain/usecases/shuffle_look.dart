import 'dart:math';

import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// A new look for the same link. Tone and dot settings stay put so the result still scans, and
/// whatever the person added themselves, a picture or a caption, is left alone.
class ShuffleLook {
  ShuffleLook([Random? random]) : _random = random ?? Random();

  final Random _random;

  StampSettings call(StampSettings settings) => settings.copyWith(
    picture: switch (settings.picture) {
      SampleStampPicture(:final sample) => SampleStampPicture(
        _pickOther(SamplePicture.values, sample),
      ),
      final OwnStampPicture own => own,
    },
    shape: _pickOther(DotShape.values, settings.shape),
    ink: _pickOther(InkColor.values, settings.ink),
    paper: _pickOther(PaperColor.values, settings.paper),
    frame: _pick(const [FrameStyle.stamp, FrameStyle.card]),
    caption: stampCaptions.contains(settings.caption)
        ? _pickOther(stampCaptions, settings.caption)
        : settings.caption,
  );

  T _pick<T>(List<T> options) => options[_random.nextInt(options.length)];

  /// Never the current one, so every press visibly changes something.
  T _pickOther<T>(List<T> options, T current) =>
      _pick([...options.where((option) => option != current)]);
}
