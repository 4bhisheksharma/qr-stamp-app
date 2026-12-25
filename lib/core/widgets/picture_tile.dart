import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/motion/springy.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// A picture to choose, cropped to fill its tile.
class PictureTile extends StatelessWidget {
  const PictureTile({
    required this.label,
    required this.picture,
    required this.isChosen,
    required this.onPressed,
    required this.height,
    super.key,
  });

  static const double _radius = 8;

  final String label;

  /// Null while it is loading.
  final ui.Image? picture;
  final bool isChosen;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () {
        if (isChosen) return;
        context.read<SoundPlayer>().play(SoundEffect.latch);
        onPressed();
      },
      builder: (context, state) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isChosen,
        image: true,
        label: label,
        child: Springy(
          scale: state.travel > 0 ? 0.96 : 1,
          lift: state.travel == 0 && state.isHeld ? 2 : 0,
          child: ControlOutline(
            color: state.isFocused ? AppColors.focus : (isChosen ? AppColors.ink : null),
            radius: _radius,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: ColoredBox(
                  color: AppColors.field,
                  child: RawImage(
                    image: picture,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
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
