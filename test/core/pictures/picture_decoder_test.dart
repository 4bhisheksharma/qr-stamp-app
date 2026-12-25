import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/core/pictures/picture_decoder.dart';

import '../../helpers/picture_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('shrinks large pictures, keeps their shape, and leaves small ones alone', () async {
    for (final (width, height, expected) in const [
      (3000, 1500, (1024, 512)),
      (1100, 2200, (512, 1024)),
      (300, 200, (300, 200)),
      (4000, 1, (1024, 1)),
    ]) {
      final picture = await decodePicture(await pictureFile(width, height), maxSide: 1024);
      expect((picture.width, picture.height), expected);
      expect(await pixelOf(picture, 0, 0), 0xFFFF0000);
    }
  });

  test('shows white through see-through pictures', () async {
    final picture = await decodePicture(await pictureFile(20, 20, (_) {}), maxSide: 1024);
    expect(await pixelOf(picture, 10, 10), 0xFFFFFFFF);
  });

  test('turns photos the right way up', () async {
    final file = await File('test/fixtures/turned_photo.jpg').readAsBytes();
    for (final (side, expected) in const [(1024, (200, 400)), (80, (40, 80))]) {
      final picture = await decodePicture(file, maxSide: side);
      expect((picture.width, picture.height), expected);
      final top = Color(await pixelOf(picture, picture.width ~/ 2, picture.height ~/ 8));
      expect((top.r > 0.9, top.b < 0.1), (true, true));
    }
  });

  test('refuses files that are not pictures', () async {
    for (final file in [
      Uint8List(0),
      Uint8List.fromList('not a picture'.codeUnits),
      (await pictureFile(50, 50)).sublist(0, 60),
    ]) {
      await expectLater(decodePicture(file, maxSide: 1024), throwsA(isA<UnreadablePicture>()));
    }
  });
}
