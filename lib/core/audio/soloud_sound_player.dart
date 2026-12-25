import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';

class SoLoudSoundPlayer implements SoundPlayer {
  /// Small enough that a click is heard as the finger lands.
  static const _bufferSize = 1024;

  final _engine = SoLoud.instance;
  final _effects = <SoundEffect, AudioSource>{};
  final _notches = <int, AudioSource>{};
  bool _muted = false;

  @override
  Future<void> load() async {
    try {
      await _engine.init(bufferSize: _bufferSize);
      _applyVolume();
      await Future.wait([
        for (final effect in SoundEffect.values)
          _engine.loadAsset(effect.asset).then((source) => _effects[effect] = source),
        for (var notch = 0; notch <= SliderNotches.count; notch++)
          _engine.loadAsset(SliderNotches.asset(notch)).then((source) => _notches[notch] = source),
      ]);
    } on Exception catch (error) {
      // Sound is a nicety: the app works the same without it.
      debugPrint('Sounds could not be loaded: $error');
    }
  }

  @override
  void play(SoundEffect effect) => _play(_effects[effect]);

  @override
  void playNotch(int notch) => _play(_notches[notch]);

  @override
  void setMuted({required bool muted}) {
    _muted = muted;
    if (_engine.isInitialized) _applyVolume();
  }

  void _applyVolume() => _engine.setGlobalVolume(_muted ? 0 : 1);

  void _play(AudioSource? source) {
    if (_muted || source == null) return;
    try {
      _engine.play(source);
    } on Exception catch (error) {
      debugPrint('A sound could not be played: $error');
    }
  }
}
