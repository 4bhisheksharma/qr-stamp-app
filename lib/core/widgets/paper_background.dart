import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';

/// Fills the page with paper: the page colour with a softer version of the stamp's grain.
class PaperBackground extends StatelessWidget {
  const PaperBackground({required this.texture, required this.child, super.key});

  final PaperTexture texture;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.page,
      child: FutureBuilder(
        future: texture.load(),
        builder: (context, loading) => CustomPaint(
          painter: loading.connectionState == ConnectionState.done && !loading.hasError
              ? GrainPainter(texture)
              : null,
          child: child,
        ),
      ),
    );
  }
}

/// Lays the page's grain over whatever is below. The texture has to be loaded.
class GrainPainter extends CustomPainter {
  const GrainPainter(this.texture);

  /// Soft enough that small labels stay easy to read.
  static const _strength = 0.5;

  final PaperTexture texture;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, texture.paint(strength: _strength));

  @override
  bool shouldRepaint(GrainPainter old) => old.texture != texture;
}
