import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/pictures/device_picture_chooser.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final file = Uint8List.fromList([1, 2, 3]);
  late Directory folder;
  late _MockImagePicker picker;

  setUpAll(() => registerFallbackValue(ImageSource.gallery));
  setUp(() async {
    picker = _MockImagePicker();
    folder = await Directory.systemTemp.createTemp('qr_stamp_test');
  });
  tearDown(() => folder.delete(recursive: true));

  DevicePictureChooser open() =>
      DevicePictureChooser(openFolder: () async => folder, picker: picker);
  void whenPicked(Future<XFile?> Function() answer) => when(
    () => picker.pickImage(
      source: any(named: 'source'),
      requestFullMetadata: any(named: 'requestFullMetadata'),
    ),
  ).thenAnswer((_) => answer());

  test('returns the chosen file, or nothing when cancelled', () async {
    final chooser = open();
    whenPicked(() async => XFile.fromData(file));
    expect(await chooser.choose(PicturePurpose.stamp), file);
    whenPicked(() async => null);
    expect(await chooser.choose(PicturePurpose.stamp), isNull);
    expect(folder.listSync(), isEmpty);
  });

  test('reports a picture that the device cannot hand over', () async {
    whenPicked(() => throw PlatformException(code: 'missing_valid_image_uri'));
    await expectLater(open().choose(PicturePurpose.stamp), throwsA(isA<UnreadablePicture>()));
  });

  test('ignores a second tap while it is open', () async {
    final chooser = open();
    final picked = Completer<XFile?>();
    whenPicked(() => picked.future);
    final first = chooser.choose(PicturePurpose.stamp);
    expect(await chooser.choose(PicturePurpose.readQr), isNull);
    picked.complete(XFile.fromData(file));
    expect(await first, file);
  });

  test('recovers a choice that Android interrupted, for what it was meant for', () async {
    whenPicked(() => Completer<XFile?>().future);
    unawaited(open().choose(PicturePurpose.readQr));
    while (folder.listSync().isEmpty || File('${folder.path}/choosing').lengthSync() == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    // Android has restarted the app behind its chooser. The choice is only made after that, and
    // takes a moment to be copied.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    var looks = 0;
    when(picker.retrieveLostData).thenAnswer(
      (_) async => ++looks < 3
          ? LostDataResponse.empty()
          : LostDataResponse(file: XFile.fromData(file), type: RetrieveType.image),
    );
    final restarted = open();
    final forStamp = restarted.recover(PicturePurpose.stamp);
    final forQr = restarted.recover(PicturePurpose.readQr);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(looks, 0);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await forStamp, isNull);
    expect(await forQr, file);
    expect(folder.listSync(), isEmpty);
    expect(await open().recover(PicturePurpose.readQr), isNull);
    expect(looks, 3);
  });
}
