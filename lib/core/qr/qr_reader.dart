import 'dart:convert';
import 'dart:typed_data';

import 'package:zxing2/qrcode.dart';

/// Finds a QR code in an image and returns its text, or null. [rgba] has four bytes per pixel.
/// A [thorough] search takes longer and also finds light codes on a dark background.
String? readQr(Uint8List rgba, int width, int height, {bool thorough = false}) {
  final source = _PixelSource(rgba, width, height);
  // The library's own guess at the alphabet is not needed: see [_textOf].
  final hints = DecodeHints()..put(DecodeHintType.characterSet, 'ISO-8859-1');
  if (thorough) hints.put(DecodeHintType.tryHarder);
  // Two ways of telling dark from light. The first copes with uneven pictures, and the second with
  // blurred ones. Scanner apps try both as well.
  for (final view in [source, if (thorough) source.invert()]) {
    for (final toBlackAndWhite in const [HybridBinarizer.new, GlobalHistogramBinarizer.new]) {
      try {
        return _textOf(QRCodeReader().decode(BinaryBitmap(toBlackAndWhite(view)), hints: hints));
      } catch (_) {
        // Besides its own exceptions, the library can trip over shapes that only resemble a code.
      }
    }
  }
  return null;
}

/// The library garbles every byte above 127, turning each one into a question mark symbol. The
/// bytes themselves are intact, so those stretches are found in the text and decoded again.
String _textOf(Result result) {
  final text = result.text;
  final segments = result.resultMetadata[ResultMetadataType.byteSegments];
  if (segments is! List<Int8List>) return text;

  final fixed = StringBuffer();
  var done = 0;
  for (final segment in segments) {
    final garbled = String.fromCharCodes([
      for (final byte in segment) byte < 0 ? unicodeReplacementCharacterRune : byte,
    ]);
    final start = text.indexOf(garbled, done);
    if (start < 0) return text;
    fixed
      ..write(text.substring(done, start))
      ..write(_decode(Uint8List.sublistView(segment)));
    done = start + garbled.length;
  }
  fixed.write(text.substring(done));
  return fixed.toString();
}

/// Nearly every code uses UTF-8. The older ones that do not are Latin.
String _decode(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

class _PixelSource extends LuminanceSource {
  _PixelSource(Uint8List rgba, super.width, super.height)
    : _brightness = Int8List(rgba.length ~/ 4) {
    for (var i = 0; i < _brightness.length; i++) {
      final index = i * 4;
      _brightness[i] = (rgba[index] + 2 * rgba[index + 1] + rgba[index + 2]) ~/ 4;
    }
  }

  final Int8List _brightness;

  @override
  Int8List getMatrix() => _brightness;

  @override
  Int8List getRow(int y, Int8List? row) =>
      Int8List.sublistView(_brightness, y * width, (y + 1) * width);
}
