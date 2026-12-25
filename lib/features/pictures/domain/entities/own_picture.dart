import 'dart:ui' show Image;

/// A picture that the person added themselves.
class OwnPicture {
  const OwnPicture({required this.id, required this.image});

  /// Later pictures have later ids.
  final String id;
  final Image image;
}
