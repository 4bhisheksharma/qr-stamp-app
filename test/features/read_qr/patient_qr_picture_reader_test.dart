import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/read_qr/data/patient_qr_picture_reader.dart';
import 'package:qr_stamp/features/stamp/data/package_qr_encoder.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/picture_files.dart';
import '../../helpers/stamp_kit.dart';

const _link = 'https://example.com/hello?from=qr';
const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// Draws an ordinary code, [side] pixels wide, at the canvas's origin.
void _drawCode(Canvas canvas, double side, {Color dark = _black, String link = _link}) {
  final matrix = const PackageQrEncoder().encode(link, minVersion: 1)!;
  final module = side / matrix.size;
  final dots = Path();
  for (var row = 0; row < matrix.size; row++) {
    for (var col = 0; col < matrix.size; col++) {
      if (matrix.isDark(row, col)) {
        dots.addRect(Rect.fromLTWH(col * module, row * module, module, module));
      }
    }
  }
  canvas.drawPath(
    dots,
    Paint()
      ..color = dark
      ..isAntiAlias = false,
  );
}

void main() {
  final kit = StampKit();
  setUpAll(kit.load);

  Future<String?> read(int width, int height, void Function(Canvas canvas) draw) async =>
      const PatientQrPictureReader().read(await pictureFile(width, height, draw));

  test('reads a plain code', () async {
    expect(
      await read(500, 500, (canvas) {
        canvas
          ..drawColor(_white, BlendMode.src)
          ..translate(50, 50);
        _drawCode(canvas, 400);
      }),
      _link,
    );
  });

  test('reads a code cropped right to its edge, also on a see-through background', () async {
    expect(await read(300, 300, (canvas) => _drawCode(canvas, 300)), _link);
  });

  test('reads a light code on a dark background', () async {
    expect(
      await read(500, 500, (canvas) {
        canvas
          ..drawColor(const Color(0xFF14233A), BlendMode.src)
          ..translate(50, 50);
        _drawCode(canvas, 400, dark: _white);
      }),
      _link,
    );
  });

  for (final degrees in const [20, 45, 90, 180, 250]) {
    test('reads a code turned by $degrees degrees', () async {
      expect(
        await read(800, 800, (canvas) {
          canvas
            ..drawColor(const Color(0xFFD8D2C4), BlendMode.src)
            ..translate(400, 400)
            ..rotate(degrees * pi / 180)
            ..translate(-200, -200)
            ..drawRect(const Rect.fromLTWH(-50, -50, 500, 500), Paint()..color = _white);
          _drawCode(canvas, 400);
        }),
        _link,
      );
    });
  }

  test('finds a small code in a large photo', () async {
    expect(
      await read(3000, 4000, (canvas) {
        canvas
          ..drawRect(
            const Rect.fromLTWH(0, 0, 3000, 4000),
            Paint()
              ..shader = Gradient.linear(Offset.zero, const Offset(3000, 4000), const [
                Color(0xFF6FA3C7),
                Color(0xFFD98C78),
              ]),
          )
          ..translate(1900, 2700)
          ..drawRect(const Rect.fromLTWH(-60, -60, 620, 620), Paint()..color = _white);
        _drawCode(canvas, 500);
      }),
      _link,
    );
  });

  test('reads a blurred code', () async {
    expect(
      await read(600, 600, (canvas) {
        canvas
          ..drawColor(_white, BlendMode.src)
          ..saveLayer(null, Paint()..imageFilter = ImageFilter.blur(sigmaX: 4, sigmaY: 4))
          ..translate(75, 75);
        _drawCode(canvas, 450);
        canvas.restore();
      }),
      _link,
    );
  });

  test('reads the stamps this app makes', () async {
    final stamp = await kit.draw(const StampSettings(link: 'नमस्ते 🙂'));
    final image = await kit.renderer.toImage(stamp, scale: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    expect(await const PatientQrPictureReader().read(bytes!.buffer.asUint8List()), 'नमस्ते 🙂');
  });

  test('finds nothing in a plain picture, and refuses other files', () async {
    expect(await read(400, 300, (canvas) => canvas.drawColor(_black, BlendMode.src)), isNull);
    await expectLater(
      const PatientQrPictureReader().read(
        Uint8List.fromList(await File('pubspec.yaml').readAsBytes()),
      ),
      throwsA(isA<UnreadablePicture>()),
    );
  });
}
