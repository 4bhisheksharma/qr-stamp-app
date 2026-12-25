import 'dart:typed_data';

import 'package:qr_stamp/core/pictures/picture_chooser.dart';

/// Chooses whatever the test puts in [next], as if the person had tapped it.
class FakePictureChooser implements PictureChooser {
  Uint8List? next;

  /// What was chosen just before Android closed the app.
  final lost = <PicturePurpose, Uint8List>{};

  @override
  Future<Uint8List?> choose(PicturePurpose purpose) async => next;

  @override
  Future<Uint8List?> recover(PicturePurpose purpose) async => lost.remove(purpose);
}
