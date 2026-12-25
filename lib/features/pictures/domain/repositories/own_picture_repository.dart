import 'dart:typed_data';

import 'package:qr_stamp/features/pictures/domain/entities/own_picture.dart';

/// The person's own pictures, kept on the device for their next visit.
abstract interface class OwnPictureRepository {
  /// How many are kept. The oldest one makes way for the next.
  static const limit = 6;

  /// Oldest first.
  List<OwnPicture> get pictures;

  /// Brings back the pictures of earlier visits.
  Future<void> restore();

  /// Opens a picture file and keeps it. Throws `UnreadablePicture` when it cannot be opened.
  Future<AddedPicture> add(Uint8List file);

  /// Returns whether the picture is gone for good.
  Future<bool> remove(String id);
}

typedef AddedPicture = ({
  String id,

  /// Whether it will still be there on the next visit.
  bool isSaved,

  /// Whether an older picture had to make way.
  bool isReplacing,
});
