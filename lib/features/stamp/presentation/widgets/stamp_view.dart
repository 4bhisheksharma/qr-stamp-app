import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

/// The stamp, as large as fits in the space it is given.
class StampView extends StatelessWidget {
  const StampView({required this.artwork, super.key});

  final StampArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final scene = artwork.scene;
    return Semantics(
      image: true,
      label: 'Preview of a QR code that opens ${artwork.link}',
      child: FittedBox(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(scene.width, scene.height),
            painter: _StampPainter(context.read<StampRenderer>(), artwork),
            isComplex: true,
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter(this.renderer, this.artwork);

  final StampRenderer renderer;
  final StampArtwork artwork;

  @override
  void paint(Canvas canvas, Size size) => renderer.paint(canvas, artwork);

  @override
  bool shouldRepaint(_StampPainter old) => old.artwork != artwork || old.renderer != renderer;
}
