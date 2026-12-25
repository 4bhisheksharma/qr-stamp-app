import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/motion/springy.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/labelled_option.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// A row of round colours to choose from.
class ColorSwatches<T extends LabelledOption> extends StatelessWidget {
  const ColorSwatches({
    required this.label,
    required this.options,
    required this.value,
    required this.colorOf,
    required this.onChanged,
    this.showLabel = true,
    super.key,
  });

  static const double _labelWidth = 88;
  static const double _largest = 24;
  static const double _gap = 10;
  static const double _narrowGap = 6;

  final String label;
  final List<T> options;
  final T value;
  final Color Function(T option) colorOf;
  final ValueChanged<T> onChanged;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SizedBox(
        height: WindowMetrics.control,
        child: Row(
          children: [
            if (showLabel)
              SizedBox(
                width: _labelWidth + _gap,
                child: ExcludeSemantics(
                  child: Text(label, style: AppTextStyles.label, maxLines: 1),
                ),
              ),
            Expanded(child: LayoutBuilder(builder: _buildColors)),
          ],
        ),
      ),
    );
  }

  Widget _buildColors(BuildContext context, BoxConstraints space) {
    // Shrinks to fit a narrow phone.
    final count = options.length;
    final gap = space.maxWidth < _largest * count + _gap * (count - 1) ? _narrowGap : _gap;
    final size = min(_largest, (space.maxWidth - gap * (count - 1)) / count);
    return Row(
      children: [
        for (final (index, option) in options.indexed)
          _Swatch(
            label: option.label,
            color: colorOf(option),
            isChosen: option == value,
            size: size,
            // The gap around each colour reacts to taps as well.
            margin: EdgeInsets.only(
              left: index == 0 ? 0 : gap / 2,
              right: index == count - 1 ? 0 : gap / 2,
            ),
            onPressed: () {
              if (option == value) return;
              context.read<SoundPlayer>().play(SoundEffect.latch);
              onChanged(option);
            },
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.isChosen,
    required this.size,
    required this.margin,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool isChosen;
  final double size;
  final EdgeInsets margin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      builder: (context, state) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isChosen,
        label: label,
        child: SizedBox(
          height: double.infinity,
          child: Padding(
            padding: margin,
            child: Center(
              child: Springy(
                scale: state.travel > 0 ? 0.92 : (state.isHeld ? 1.14 : 1),
                child: SizedBox.square(
                  dimension: size,
                  child: ControlOutline(
                    color: state.isFocused ? AppColors.focus : (isChosen ? AppColors.ink : null),
                    radius: ColorSwatches._largest,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x2E16191D)),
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
