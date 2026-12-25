import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import 'stamp_kit.dart';

/// Shuffle can land on any of these looks, so every one has to scan. Each picture has its own test
/// file, because files run side by side.
void scanEveryLook(SamplePicture sample) {
  final kit = StampKit();
  setUpAll(kit.load);

  final base = StampSettings(picture: SampleStampPicture(sample));
  for (final shape in DotShape.values) {
    test('${shape.label} dots scan over ${sample.label} in every colour and frame', () async {
      final looks = [
        for (final ink in InkColor.values)
          for (final paper in PaperColor.values)
            base.copyWith(shape: shape, ink: ink, paper: paper),
        for (final frame in FrameStyle.values)
          for (final detail in CodeDetail.values)
            base.copyWith(shape: shape, frame: frame, detail: detail),
      ];
      final unreadable = [
        for (final look in looks)
          if (await kit.scan(look) case final score when score.readable < score.total)
            '${look.ink.label} on ${look.paper.label}, ${look.frame.label}, ${look.detail.label}: '
                '${score.readable} of ${score.total}',
      ];
      expect(unreadable, isEmpty);
    });
  }
}
