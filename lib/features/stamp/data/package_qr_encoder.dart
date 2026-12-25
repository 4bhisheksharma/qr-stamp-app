import 'dart:convert';
import 'dart:typed_data';

import 'package:qr/qr.dart';
import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';
import 'package:qr_stamp/features/stamp/domain/services/qr_encoder.dart';

class PackageQrEncoder implements QrEncoder {
  const PackageQrEncoder();

  @override
  QrMatrix? encode(String text, {required int minVersion}) {
    final QrImage image;
    try {
      image = QrImage(
        QrCode(
          payload: QrPayload.fromTypedData(utf8.encode(text)),
          errorCorrectLevel: QrErrorCorrectLevel.high,
          minTypeNumber: minVersion,
        ),
      );
    } on InputTooLongException {
      return null;
    }

    final size = image.moduleCount;
    final dark = Uint8List(size * size);
    for (var row = 0; row < size; row++) {
      for (var col = 0; col < size; col++) {
        if (image.isDark(row, col)) dark[row * size + col] = 1;
      }
    }
    return QrMatrix(version: image.typeNumber, dark: dark);
  }
}
