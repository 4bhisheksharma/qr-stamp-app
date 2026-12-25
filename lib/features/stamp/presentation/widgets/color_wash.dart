import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/widgets/paper_background.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

/// Fills the space behind the stamp with the picture's own colours, like ink soaked into the paper.
class ColorWash extends StatefulWidget {
  const ColorWash({required this.artwork, super.key});

  final StampArtwork artwork;

  @override
  State<ColorWash> createState() => _ColorWashState();
}

class _ColorWashState extends State<ColorWash> {
  static const _strength = 0.55;

  late ui.Image _wash = _soak();

  ui.Image _soak() => context.read<StampRenderer>().wash(widget.artwork);

  @override
  void didUpdateWidget(ColorWash old) {
    super.didUpdateWidget(old);
    final now = widget.artwork;
    if (now.picture == old.artwork.picture && now.look == old.artwork.look) return;
    _wash.dispose();
    _wash = _soak();
  }

  @override
  void dispose() {
    _wash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: GrainPainter(context.read<PaperTexture>()),
        child: RawImage(
          image: _wash,
          fit: BoxFit.fill,
          opacity: const AlwaysStoppedAnimation(_strength),
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}
