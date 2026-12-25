import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every sound and font licence is in the app', () async {
    final files = [
      for (final effect in SoundEffect.values) effect.asset,
      for (var notch = 0; notch <= SliderNotches.count; notch++) SliderNotches.asset(notch),
      ...AppFonts.licenses.values,
    ];
    for (final file in files) {
      expect((await rootBundle.load(file)).lengthInBytes, greaterThan(44), reason: file);
    }
  });

  test('finds the notch nearest to a position', () {
    expect(SliderNotches.nearest(0), 0);
    expect(SliderNotches.nearest(0.5), 12);
    expect(SliderNotches.nearest(1.2), SliderNotches.count);
  });
}
