import 'package:qr_stamp/features/print/domain/entities/print_job.dart';

/// Takes a printed file out of the app.
abstract interface class FileDelivery {
  /// Puts pictures in the photo library, and asks where to put anything else. False when the
  /// person changed their mind. Throws [PhotosNotAllowed] when they said no before.
  Future<bool> save(PrintedFile file);

  /// Copies a picture, to paste in another app.
  Future<void> copy(PrintedFile picture);
}

/// The person does not let the app add pictures to their photo library.
class PhotosNotAllowed implements Exception {
  const PhotosNotAllowed();
}
