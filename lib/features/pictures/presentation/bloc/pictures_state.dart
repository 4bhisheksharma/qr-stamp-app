part of 'pictures_bloc.dart';

final class PicturesState extends Equatable {
  const PicturesState({this.pictures = const [], this.news});

  /// Oldest first.
  final List<OwnPicture> pictures;

  /// What just happened, if there is anything to tell.
  final PictureNews? news;

  @override
  List<Object?> get props => [pictures, news];
}

/// Something that happened once. No two are equal, so the same thing can happen twice in a row.
sealed class PictureNews {}

final class PictureAdded extends PictureNews {
  PictureAdded(this.id, {required this.isSaved, required this.isReplacing});

  final String id;
  final bool isSaved;
  final bool isReplacing;
}

final class PictureDropped extends PictureNews {
  PictureDropped({required this.isDeleted});

  /// False when it may be back on the next visit.
  final bool isDeleted;
}

final class PictureUnreadable extends PictureNews {}
