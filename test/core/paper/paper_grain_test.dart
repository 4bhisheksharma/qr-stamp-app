import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/paper/paper_grain.dart';

void main() {
  test('is the same paper as on the web, pixel for pixel', () {
    // An FNV-1a checksum. The expected value was taken from the web version's texture.
    var checksum = 0x811C9DC5;
    for (final byte in PaperGrain.draw()) {
      checksum = ((checksum ^ byte) * 0x01000193) & 0xFFFFFFFF;
    }
    expect(checksum, 0x3CB6B426);
  });
}
