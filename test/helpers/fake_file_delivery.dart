import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/services/file_delivery.dart';

/// Keeps what was saved and copied, for a test to look at.
class FakeFileDelivery implements FileDelivery {
  final saved = <PrintedFile>[];
  final copied = <PrintedFile>[];

  @override
  Future<bool> save(PrintedFile file) async {
    saved.add(file);
    return true;
  }

  @override
  Future<void> copy(PrintedFile picture) async => copied.add(picture);
}
