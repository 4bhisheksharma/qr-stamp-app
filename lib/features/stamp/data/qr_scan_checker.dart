import 'dart:isolate';
import 'dart:ui';

import 'package:qr_stamp/features/stamp/data/picture_painting.dart';
import 'package:qr_stamp/features/stamp/data/qr_reader.dart';
import 'package:qr_stamp/features/stamp/domain/entities/scan_score.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/scan_checker.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

/// Pixels to look for a code in, ready to be handed to another isolate.
typedef _Frame = ({TransferableTypedData rgba, int width, int height});

/// One way of looking at the stamp, as a few nearly identical frames. A phone sees many frames as
/// the hand moves, so a view counts as readable when any of its frames is. With only one frame, a
/// good stamp can fail purely because of how its dots happen to line up with the pixels.
typedef _View = List<_Frame>;

class QrScanChecker implements ScanChecker {
  const QrScanChecker(this._renderer);

  static const double _sharpPixels = 8;
  static const _smallPixels = [3.5, 3.7];

  /// Shrinking to these and enlarging again loses about as much detail as a slightly soft camera.
  static const _softPixels = [2.5, 2.4, 2.65];

  /// Scale of the default download, where fine detail such as paper grain is at its clearest.
  static const double _downloadScale = 2;

  static const _white = Color(0xFFFFFFFF);

  final StampRenderer _renderer;

  @override
  Future<ScanScore> check(StampArtwork artwork) async {
    final views = await _look(artwork);
    final link = artwork.link;
    final readable = await Isolate.run(() => _countReadable(views, link));
    return ScanScore(readable: readable, total: views.length);
  }

  /// Four views of the stamp: up close, as downloaded, far away, and out of focus.
  Future<List<_View>> _look(StampArtwork artwork) async {
    final sharp = await _renderer.toImage(
      artwork,
      scale: _sharpPixels / artwork.scene.moduleSize,
      backdrop: _white,
    );
    Future<_Frame> small(double pixels) async =>
        _takeFrame(await _resize(sharp, pixels / _sharpPixels));
    Future<_Frame> soft(double pixels) async {
      final shrunk = await _resize(sharp, pixels / _sharpPixels);
      final enlarged = await _resize(shrunk, 2);
      shrunk.dispose();
      return _takeFrame(enlarged);
    }

    final views = [
      [await _takeFrame(await _renderer.toImage(artwork, scale: _downloadScale, backdrop: _white))],
      await Future.wait(_smallPixels.map(small)),
      await Future.wait(_softPixels.map(soft)),
      // Taken last, because this lets go of the image the others are made from.
      [await _takeFrame(sharp)],
    ];
    return views;
  }

  Future<Image> _resize(Image image, double factor) {
    final width = (image.width * factor).round();
    final height = (image.height * factor).round();
    return drawImage(
      width,
      height,
      (canvas) => canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & Size(width.toDouble(), height.toDouble()),
        // Medium is the one that averages pixels when shrinking. High is smoother when enlarging.
        Paint()..filterQuality = factor < 1 ? FilterQuality.medium : FilterQuality.high,
      ),
    );
  }

  /// Copies the pixels out and lets go of the image.
  Future<_Frame> _takeFrame(Image image) async {
    final bytes = await image.toByteData();
    final frame = (
      rgba: TransferableTypedData.fromList([bytes!]),
      width: image.width,
      height: image.height,
    );
    image.dispose();
    return frame;
  }
}

int _countReadable(List<_View> views, String link) => views
    .where(
      (frames) => frames.any(
        (frame) =>
            readQr(frame.rgba.materialize().asUint8List(), frame.width, frame.height) == link,
      ),
    )
    .length;
