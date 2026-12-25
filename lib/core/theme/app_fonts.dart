abstract final class AppFonts {
  /// Headings, and the price and watermark on a stamp.
  static const sign = 'Chango';

  /// Everything else, and the caption on a stamp.
  static const body = 'B612 Mono';

  /// Numbers on the small lit displays.
  static const readout = 'VT323';

  /// The licence that has to travel with each font.
  static const licenses = {
    sign: 'assets/fonts/OFL-chango.txt',
    body: 'assets/fonts/OFL-b612mono.txt',
    readout: 'assets/fonts/OFL-vt323.txt',
  };
}
