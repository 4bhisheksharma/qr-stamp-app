import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/services/file_delivery.dart';

class DeviceFileDelivery implements FileDelivery {
  const DeviceFileDelivery();

  @override
  Future<bool> save(PrintedFile file) =>
      file.type == PrintedFileType.png ? _addToPhotos(file) : _askWhereToSave(file);

  Future<bool> _addToPhotos(PrintedFile file) async {
    try {
      await Gal.putImageBytes(file.bytes, name: file.name);
      return true;
    } on GalException catch (error, stack) {
      if (error.type == GalExceptionType.permissionDenied) {
        Error.throwWithStackTrace(const PhotosNotAllowed(), stack);
      }
      rethrow;
    }
  }

  Future<bool> _askWhereToSave(PrintedFile file) async {
    final savedAs = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        data: file.bytes,
        fileName: file.fullName,
        mimeTypesFilter: [file.type.mimeType],
      ),
    );
    return savedAs != null;
  }

  @override
  Future<void> copy(PrintedFile picture) => Pasteboard.writeImage(picture.bytes);
}
