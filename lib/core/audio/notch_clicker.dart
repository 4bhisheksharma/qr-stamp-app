import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';

/// Clicks as a slider passes its notches.
class NotchClicker {
  NotchClicker(this._player);

  /// Fast drags skip notches instead of turning into a buzz.
  static const _minGap = Duration(milliseconds: 32);

  final SoundPlayer _player;
  final _sinceLast = Stopwatch();
  int? _last;

  /// Call with each new position, from 0 to 1.
  void moveTo(double position) {
    final notch = SliderNotches.nearest(position);
    if (notch == _last || (_sinceLast.isRunning && _sinceLast.elapsed < _minGap)) return;
    _last = notch;
    _sinceLast
      ..reset()
      ..start();
    _player.playNotch(notch);
  }
}
