import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/graphics/inset_decoration.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/labelled_option.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// Mechanical keys that latch down one at a time, like a cassette deck.
class LatchKeys<T extends LabelledOption> extends StatelessWidget {
  const LatchKeys({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.showLabel = false,
    this.faceOf,
    super.key,
  });

  static const _leastFlex = 9;
  static const _disabledOpacity = 0.45;

  final String label;
  final List<T> options;
  final T value;

  /// Null when nothing can be chosen.
  final ValueChanged<T>? onChanged;
  final bool showLabel;

  /// Draws something in place of an option's label, which screen readers still say.
  final Widget Function(T option)? faceOf;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final track = Container(
      height: WindowMetrics.control,
      padding: const EdgeInsets.fromLTRB(3, 3, 3, 6),
      decoration: const InsetDecoration(
        radius: 8,
        color: AppColors.soot,
        insets: [BoxShadow(offset: Offset(0, 2), blurRadius: 2.6)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          for (final option in options)
            Expanded(
              // Longer words get wider keys. A drawing takes the same room on every key.
              flex: faceOf == null ? _leastFlex + option.label.length : 1,
              child: _Key(
                label: option.label,
                isLatched: option == value,
                onPressed: onChanged == null
                    ? null
                    : () {
                        if (option == value) return;
                        context.read<SoundPlayer>().play(SoundEffect.latch);
                        onChanged(option);
                      },
                child: faceOf?.call(option),
              ),
            ),
        ],
      ),
    );
    final keys = Opacity(opacity: onChanged == null ? _disabledOpacity : 1, child: track);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: showLabel
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 5,
              children: [
                ExcludeSemantics(child: Text(label, style: AppTextStyles.label)),
                keys,
              ],
            )
          : keys,
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.isLatched, required this.onPressed, this.child});

  static const double _latchedTravel = 2;
  static const double _fullTravel = 3;

  final String label;
  final bool isLatched;
  final VoidCallback? onPressed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      builder: (context, state) {
        final rest = isLatched ? _latchedTravel : 0.0;
        final down = rest + (_fullTravel - rest) * state.travel;
        return Semantics(
          inMutuallyExclusiveGroup: true,
          checked: isLatched,
          label: label,
          excludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, down),
            child: ControlOutline(
              color: state.isFocused ? AppColors.focus : null,
              radius: 5,
              gap: 1,
              child: Container(
                decoration: isLatched ? _latched : _up,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned.fill(
                      left: 4,
                      right: 4,
                      bottom: 5,
                      child: Center(
                        child: DefaultTextStyle.merge(
                          style: AppTextStyles.button.copyWith(color: AppColors.keyText, height: 1),
                          maxLines: 1,
                          child: FittedBox(fit: BoxFit.scaleDown, child: child ?? Text(label)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _Lamp(isLit: isLatched),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static const _up = InsetDecoration(
    radius: 5,
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.keyTop, AppColors.keyBottom],
    ),
    shadows: [BoxShadow(color: AppColors.keyEdge, offset: Offset(0, _fullTravel))],
    insets: [BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(0, 1))],
  );

  static const _latched = InsetDecoration(
    radius: 5,
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.keyPressedTop, AppColors.keyPressedBottom],
    ),
    shadows: [BoxShadow(color: AppColors.keyEdge, offset: Offset(0, 1))],
    insets: [BoxShadow(color: Color(0x47000000), offset: Offset(0, 2), blurRadius: 2.6)],
  );
}

/// The light at the foot of each key.
class _Lamp extends StatelessWidget {
  const _Lamp({required this.isLit});

  final bool isLit;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 16,
      height: 3,
      decoration: BoxDecoration(
        color: isLit ? AppColors.tomato : AppColors.keyLampOff,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: isLit ? AppColors.tomato : AppColors.tomato.withValues(alpha: 0),
            blurRadius: 4.3,
          ),
        ],
      ),
    );
  }
}
