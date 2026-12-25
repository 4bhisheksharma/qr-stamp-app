import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/stamp/data/canvas_picture_sampler.dart';
import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/web_scenes.dart';

const _side = 64;

void main() {
  final pixels = Uint8List(_side * _side * 4);
  for (var i = 0; i < _side * _side; i++) {
    pixels[i * 4] = i * 37;
    pixels[i * 4 + 1] = i * 91 + 40;
    pixels[i * 4 + 2] = i * 13 + 200;
    pixels[i * 4 + 3] = 255;
  }

  final looks = jsonDecode(File('test/fixtures/web_tone.json').readAsStringSync()) as List;
  for (final web in looks.cast<Json>()) {
    double setting(String name) => (web[name] as num).toDouble();
    final settings = StampSettings(
      brightness: setting('brightness'),
      contrast: setting('contrast'),
      saturation: setting('saturation'),
    );

    test('tone ${settings.brightness}, ${settings.contrast}, ${settings.saturation} measures as '
        'bright as on the web', () {
      final averages = averageBrightness(
        pixels,
        _side,
        PictureLook.of(settings).toneMatrix,
        web['modules'] as int,
      );
      final expected = (web['averages'] as List).cast<num>();
      expect(averages, hasLength(expected.length));
      for (final (i, average) in averages.indexed) {
        // Colours far outside the range are cut off once here, and twice on the web.
        expect(average, closeTo(expected[i], 0.004));
      }
    });
  }
}
