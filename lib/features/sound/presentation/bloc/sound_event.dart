part of 'sound_bloc.dart';

sealed class SoundEvent extends Equatable {
  const SoundEvent();

  @override
  List<Object?> get props => [];
}

final class SoundToggled extends SoundEvent {
  const SoundToggled();
}
