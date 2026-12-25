import 'dart:typed_data';

abstract interface class QrPictureReader {
  /// The text of the QR code in a picture file, or null when there is none to be found. Throws
  /// `UnreadablePicture` when the file cannot be opened.
  Future<String?> read(Uint8List file);
}
