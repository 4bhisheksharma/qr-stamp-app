import 'dart:typed_data';

import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';
import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/stamp/domain/services/picture_sampler.dart';
import 'package:qr_stamp/features/stamp/domain/services/qr_encoder.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/build_scene.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// Turns a design into a stamp. The slower steps remember their last answer, so moving a dot slider
/// does not encode the link or measure the picture again.
class ComposeArtwork {
  ComposeArtwork({
    required this._encoder,
    required this._pictures,
    required this._sampler,
    required this._buildScene,
  });

  final QrEncoder _encoder;
  final PictureRepository _pictures;
  final PictureSampler _sampler;
  final BuildScene _buildScene;

  final _matrix = _Remembered<QrMatrix?>();
  final _brightness = _Remembered<Future<Float32List>>();

  Future<StampResult> call(StampSettings settings) async {
    final link = settings.link.trim();
    if (link.isEmpty) return const StampWithoutLink();

    final matrix = _matrix.get((link, settings.detail), () {
      final minVersion = switch (settings.detail) {
        CodeDetail.coarse => 3,
        CodeDetail.standard => 6,
        CodeDetail.fine => 9,
      };
      return _encoder.encode(link, minVersion: minVersion);
    });
    if (matrix == null) return const StampLinkTooLong();

    final picture = await _pictures.load(settings.picture);
    final look = PictureLook.of(settings);
    final brightness = await _brightness.get((
      picture,
      look,
      matrix.size,
    ), () => _sampler.brightnessOf(picture, look, modules: matrix.size));

    return StampArtwork(
      link: link,
      scene: _buildScene(matrix, brightness, settings),
      picture: picture,
      look: look,
    );
  }
}

/// Keeps the answer to the latest question.
class _Remembered<T> {
  Object? _question;
  late T _answer;

  T get(Object question, T Function() work) {
    if (question != _question) {
      _answer = work();
      _question = question;
    }
    return _answer;
  }
}
