part of 'pictures_bloc.dart';

sealed class PicturesEvent extends Equatable {
  const PicturesEvent();

  @override
  List<Object?> get props => [];
}

/// The app has started.
final class PicturesOpened extends PicturesEvent {
  const PicturesOpened();
}

final class PictureUploadPressed extends PicturesEvent {
  const PictureUploadPressed();
}

final class PictureRemoved extends PicturesEvent {
  const PictureRemoved(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
