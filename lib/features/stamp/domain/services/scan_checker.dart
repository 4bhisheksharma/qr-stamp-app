import 'package:qr_stamp/features/stamp/domain/entities/scan_score.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';

abstract interface class ScanChecker {
  /// Reads the finished stamp the way a phone would, and compares the text with the link.
  Future<ScanScore> check(StampArtwork artwork);
}
