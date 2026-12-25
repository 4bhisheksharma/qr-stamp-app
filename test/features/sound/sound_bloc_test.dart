import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';

import '../../helpers/mocks.dart';

void main() {
  final player = MockSoundPlayer();

  blocTest<SoundBloc, SoundState>(
    'silences the player, then lets it be heard again',
    build: () => SoundBloc(player: player),
    act: (bloc) => bloc
      ..add(const SoundToggled())
      ..add(const SoundToggled()),
    expect: () => const [SoundState(enabled: false), SoundState()],
    verify: (_) => verifyInOrder([
      () => player.setMuted(muted: true),
      () => player.setMuted(muted: false),
      () => player.play(SoundEffect.key),
    ]),
  );
}
