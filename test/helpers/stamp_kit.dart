import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/features/stamp/data/canvas_picture_sampler.dart';
import 'package:qr_stamp/features/stamp/data/canvas_stamp_renderer.dart';
import 'package:qr_stamp/features/stamp/data/package_qr_encoder.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/data/qr_scan_checker.dart';
import 'package:qr_stamp/features/stamp/data/stamp_picture_repository.dart';
import 'package:qr_stamp/features/stamp/domain/entities/scan_score.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/build_scene.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/compose_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import 'mocks.dart';
import 'print_fonts.dart';

/// The real stamp engine, put together as the app does it.
class StampKit {
  final renderer = CanvasStampRenderer(PaperTexture());
  final compose = ComposeArtwork(
    encoder: const PackageQrEncoder(),
    pictures: StampPictureRepository(MockOwnPictureRepository()),
    sampler: CanvasPictureSampler(),
    buildScene: const BuildScene(PainterTextMeasurer()),
  );

  Future<void> load() async {
    await loadPrintFonts();
    await renderer.load();
  }

  Future<StampArtwork> draw(StampSettings settings) async =>
      await compose(settings) as StampArtwork;

  Future<ScanScore> scan(StampSettings settings) async =>
      QrScanChecker(renderer).check(await draw(settings));
}
