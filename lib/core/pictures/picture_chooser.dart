import 'dart:typed_data';

/// What a picture is being chosen for.
enum PicturePurpose {
  /// To go behind the dots.
  stamp,

  /// To copy the text of the QR code in it.
  readQr,
}

/// Lets the person choose a picture from their device.
abstract interface class PictureChooser {
  /// The chosen file, or null when they changed their mind. Throws [UnreadablePicture] when the
  /// device cannot hand it over.
  Future<Uint8List?> choose(PicturePurpose purpose);

  /// Android may close the app while its picture chooser is open. This returns what was chosen
  /// then, once the app is back.
  Future<Uint8List?> recover(PicturePurpose purpose);
}

/// A file that is not a picture, or one that this device cannot open.
class UnreadablePicture implements Exception {
  const UnreadablePicture();
}
