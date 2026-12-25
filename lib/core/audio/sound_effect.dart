/// Every sound in the app. The files were rendered from the website's own sound code.
enum SoundEffect {
  /// A push key bottoming out, then springing back.
  key('key'),

  /// A cassette-deck key catching on its latch.
  latch('latch'),

  /// A heavy rocker switch snapping over.
  rocker('rocker'),

  /// Cards being riffled.
  shuffle('shuffle'),

  /// The lever, a two second print run and the closing bell.
  printer('printer');

  const SoundEffect(this._file);

  final String _file;

  String get asset => 'assets/audio/$_file.wav';
}

/// The clicks of a slider: one for each notch along it, rising in pitch.
abstract final class SliderNotches {
  /// Notches along the full length. There is one more sound than this, as both ends click.
  static const count = 24;

  static String asset(int notch) => 'assets/audio/notch_${notch.toString().padLeft(2, '0')}.wav';

  /// The notch nearest to a position from 0 to 1.
  static int nearest(double position) => (position.clamp(0, 1) * count).round();
}
