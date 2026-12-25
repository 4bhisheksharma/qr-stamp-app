import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/stamp/data/qr_reader.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/stamp_kit.dart';

void main() {
  final kit = StampKit();
  setUpAll(kit.load);

  Future<String?> read(StampSettings settings, {required double scale}) async {
    final image = await kit.renderer.toImage(
      await kit.draw(settings),
      scale: scale,
      backdrop: const Color(0xFFFFFFFF),
    );
    final pixels = await image.toByteData();
    final text = readQr(pixels!.buffer.asUint8List(), image.width, image.height);
    image.dispose();
    return text;
  }

  test('warns about dots that are too small to scan', () async {
    const tiny = StampSettings(dotSize: 0.3, minDot: 0.15, spotDots: 0.2, spotSize: 1);
    final score = await kit.scan(tiny);
    expect(score.readable, lessThan(score.total));
  });

  for (final link in const [
    'नमस्ते दुनिया',
    'https://example.com/café?q=naïve',
    '日本語のテキスト',
    'Scan me 🙂🎉',
    'HELLO WORLD 123',
    '0123456789',
    'first line\nsecond line',
  ]) {
    test('reads back "${link.replaceAll('\n', ' / ')}"', () async {
      expect(await read(StampSettings(link: link), scale: 2), link);
    });
  }

  for (final scale in const [1.0, 2.0, 4.0]) {
    for (final detail in CodeDetail.values) {
      test('a ${scale.round()}x download with ${detail.label} detail scans', () async {
        const link = 'https://example.com/hello';
        expect(
          await read(
            StampSettings(link: link, detail: detail),
            scale: scale,
          ),
          link,
        );
      });
    }
  }

  test('finds nothing in a plain picture', () async {
    final picture = (await kit.draw(const StampSettings())).picture;
    final pixels = await picture.toByteData();
    expect(readQr(pixels!.buffer.asUint8List(), picture.width, picture.height), isNull);
  });
}
