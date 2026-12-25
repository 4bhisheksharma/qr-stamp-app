import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/widgets/cached_paint.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

/// The stamp and its shadow, as large as fits in the space it is given.
class StampView extends StatelessWidget {
  const StampView({required this.artwork, super.key});

  final StampArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final renderer = context.read<StampRenderer>();
    return Center(
      child: AspectRatio(
        aspectRatio: artwork.scene.width / artwork.scene.height,
        child: Semantics(
          image: true,
          label: 'Preview of a QR code that opens ${artwork.link}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedPaint(
                painter: _ShadowPainter(renderer, artwork),
                margin: _ShadowPainter.reach,
                maxPixelRatio: 1,
              ),
              CachedPaint(painter: _StampPainter(renderer, artwork)),
            ],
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
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / artwork.scene.width);
    renderer.paint(canvas, artwork);
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.artwork != artwork || old.renderer != renderer;
}

/// A tight shadow where the paper touches the page, and a wide one below it.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.renderer, this.artwork);

  /// How far the widest shadow shows past the paper.
  static const double reach = 80;

  static const _shadows = [
    (offset: Offset(0, 1), blur: 2.0, color: Color(0x4016191D)),
    (offset: Offset(0, 14), blur: 28.0, color: Color(0x4716191D)),
  ];

  final StampRenderer renderer;
  final StampArtwork artwork;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / artwork.scene.width;
    final outline = renderer
        .outline(artwork)
        .transform(Matrix4.diagonal3Values(scale, scale, 1).storage);
    for (final (:offset, :blur, :color) in _shadows.reversed) {
      canvas.drawPath(
        outline.shift(offset),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }
  }

  /// Only the shape of the paper matters.
  @override
  bool shouldRepaint(_ShadowPainter old) {
    final now = artwork.scene;
    final before = old.artwork.scene;
    return now.height != before.height ||
        now.paper.radius != before.paper.radius ||
        now.paper.holeRadius != before.paper.holeRadius ||
        now.paper.holes.length != before.paper.holes.length;
  }
}
