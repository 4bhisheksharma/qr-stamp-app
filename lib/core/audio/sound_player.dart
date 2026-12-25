import 'package:qr_stamp/core/audio/sound_effect.dart';

/// Plays the app's sounds. Until it has loaded, or if the device has no sound, it stays silent.
abstract interface class SoundPlayer {
  Future<void> load();

  void play(SoundEffect effect);

  /// Clicks one notch of a slider, numbered from 0 to [SliderNotches.count].
  void playNotch(int notch);

  /// Also silences sounds that are already playing, such as a print run.
  void setMuted({required bool muted});
}
