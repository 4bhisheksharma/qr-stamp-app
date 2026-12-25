import 'dart:typed_data';

import 'package:qr_stamp/features/print/domain/entities/print_job.dart';

abstract interface class PrintFileMaker {
  /// The contents of the file that [job] asks for.
  Future<Uint8List> make(PrintJob job);
}
