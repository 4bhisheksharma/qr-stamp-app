import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';

abstract interface class QrEncoder {
  /// Encodes text at the highest error correction, in a code of at least [minVersion]. Returns
  /// null when it cannot fit in any QR code.
  QrMatrix? encode(String text, {required int minVersion});
}
