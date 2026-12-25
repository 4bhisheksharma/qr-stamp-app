part of 'artwork_bloc.dart';

final class ArtworkState extends Equatable {
  const ArtworkState([this.result]);

  /// Null until the first stamp is ready.
  final StampResult? result;

  StampArtwork? get artwork => switch (result) {
    final StampArtwork artwork => artwork,
    _ => null,
  };

  @override
  List<Object?> get props => [result];
}
