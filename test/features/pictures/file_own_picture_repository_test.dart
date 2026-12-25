import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/pictures/data/file_own_picture_repository.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';

import '../../helpers/picture_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() async => folder = await Directory.systemTemp.createTemp('qr_stamp_test'));
  tearDown(() => folder.delete(recursive: true));

  FileOwnPictureRepository open() => FileOwnPictureRepository(openFolder: () async => folder);

  /// As on the next visit. Every picture in these tests has its own width.
  Future<List<int>> widthsAfterRestart() async {
    final pictures = open();
    await pictures.restore();
    return [for (final picture in pictures.pictures) picture.image.width];
  }

  test('keeps pictures in order and forgets the one asked for', () async {
    final pictures = open();
    for (final width in [11, 12, 13]) {
      final added = await pictures.add(await pictureFile(width, 10));
      expect((added.isSaved, added.isReplacing), (true, false));
    }
    expect(await widthsAfterRestart(), [11, 12, 13]);

    expect(await pictures.remove(pictures.pictures[1].id), isTrue);
    expect([for (final picture in pictures.pictures) picture.image.width], [11, 13]);
    expect(await widthsAfterRestart(), [11, 13]);
  });

  test('a restored picture looks the same and has the same id', () async {
    final pictures = open();
    final (:id, isSaved: _, isReplacing: _) = await pictures.add(await pictureFile(30, 20));
    final again = open();
    await again.restore();
    expect(again.pictures.single.id, id);
    expect(await pixelOf(again.pictures.single.image, 5, 5), 0xFFFF0000);
  });

  test('keeps only the latest few', () async {
    final pictures = open();
    const limit = OwnPictureRepository.limit;
    final replaced = [
      for (var n = 1; n <= limit + 1; n++)
        (await pictures.add(await pictureFile(n, 10))).isReplacing,
    ];
    expect(replaced, [for (var n = 1; n <= limit; n++) false, true]);
    expect(await widthsAfterRestart(), [for (var n = 2; n <= limit + 1; n++) n]);
    expect(Directory('${folder.path}/pictures').listSync(), hasLength(limit));
  });

  test('skips damaged files and opens the rest', () async {
    await open().add(await pictureFile(11, 10));
    await File('${folder.path}/pictures/0.png').writeAsString('oops');
    await File('${folder.path}/pictures/9.png.part').writeAsString('half');
    expect(await widthsAfterRestart(), [11]);
  });

  test('says so when a picture cannot be saved, and still shows it', () async {
    // A file where the folder should be, so that nothing can be written.
    await File('${folder.path}/pictures').writeAsString('in the way');
    final pictures = open();
    final added = await pictures.add(await pictureFile(11, 10));
    expect((added.isSaved, pictures.pictures.length), (false, 1));
    expect(await pictures.remove(added.id), isFalse);
    expect(pictures.pictures, isEmpty);
  });

  test('refuses files that are not pictures', () async {
    final pictures = open();
    await expectLater(
      pictures.add(await File('pubspec.yaml').readAsBytes()),
      throwsA(isA<UnreadablePicture>()),
    );
    expect(pictures.pictures, isEmpty);
  });
}
