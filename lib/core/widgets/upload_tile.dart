import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/motion/springy.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/app_icon.dart';
import 'package:qr_stamp/core/widgets/picture_tile.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// An empty tile that asks for a picture.
class UploadTile extends StatelessWidget {
  const UploadTile({
    required this.text,
    required this.label,
    required this.height,
    required this.onPressed,
    super.key,
  });

  final String text;

  /// What it does, for screen readers.
  final String label;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () {
        context.read<SoundPlayer>().play(SoundEffect.key);
        onPressed();
      },
      builder: (context, state) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Springy(
          scale: state.travel > 0 ? 0.96 : 1,
          lift: state.travel == 0 && state.isHeld ? 2 : 0,
          child: ControlOutline(
            color: state.isFocused ? AppColors.focus : null,
            radius: PictureTile.radius,
            child: CustomPaint(
              painter: _DashedPainter(fill: state.isHeld ? AppColors.field : AppColors.surface),
              child: SizedBox(
                height: height,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle.merge(
                      style: AppTextStyles.small.copyWith(fontWeight: FontWeight.w700),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 1,
                        children: [const AppIcon(AppIcons.plus), Text(text)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({required this.fill});

  static const double _dash = 3;

  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      const Radius.circular(PictureTile.radius - 0.5),
    );
    canvas.drawRRect(box, Paint()..color = fill);

    final line = Paint()
      ..color = AppColors.idle
      ..style = PaintingStyle.stroke;
    for (final edge in (Path()..addRRect(box)).computeMetrics()) {
      // A whole number of dashes, so the last one does not run into the first.
      final step = edge.length / (edge.length / (_dash * 2)).round();
      for (var at = 0.0; at < edge.length - 0.01; at += step) {
        canvas.drawPath(edge.extractPath(at, at + step / 2), line);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.fill != fill;
}
