part of 'sound_bloc.dart';

final class SoundState extends Equatable {
  const SoundState({this.enabled = true});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
