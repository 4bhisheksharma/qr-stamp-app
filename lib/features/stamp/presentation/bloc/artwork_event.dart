part of 'artwork_bloc.dart';

sealed class ArtworkEvent extends Equatable {
  const ArtworkEvent();
}

/// The design changed, so the stamp has to be drawn again.
final class ArtworkRequested extends ArtworkEvent {
  const ArtworkRequested(this.settings);

  final StampSettings settings;

  @override
  List<Object?> get props => [settings];
}
