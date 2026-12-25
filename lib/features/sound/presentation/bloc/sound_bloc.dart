import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';

part 'sound_event.dart';
part 'sound_state.dart';

/// Whether the app makes any sound.
class SoundBloc extends Bloc<SoundEvent, SoundState> {
  SoundBloc({required this._player}) : super(const SoundState()) {
    on<SoundToggled>(_onToggled);
  }

  final SoundPlayer _player;

  void _onToggled(SoundToggled event, Emitter<SoundState> emit) {
    final next = SoundState(enabled: !state.enabled);
    _player.setMuted(muted: !next.enabled);
    // The button that turned the sound back on is the first thing to be heard.
    if (next.enabled) _player.play(SoundEffect.key);
    emit(next);
  }
}
