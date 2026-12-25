import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/graphics/inset_decoration.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// An illuminated rocker switch with its name beside it, or above it when [stacked].
class RockerSwitch extends StatelessWidget {
  const RockerSwitch({
    required this.label,
    required this.isOn,
    required this.onChanged,
    required this.height,
    this.stacked = false,
    super.key,
  });

  final String label;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  /// The least it takes up. It is never too short for the switch itself.
  final double height;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final name = Text(label, style: AppTextStyles.label, maxLines: 1);
    return Pressable(
      onPressed: () {
        context.read<SoundPlayer>().play(SoundEffect.rocker);
        onChanged(!isOn);
      },
      builder: (context, state) => Semantics(
        toggled: isOn,
        label: label,
        excludeSemantics: true,
        child: ControlOutline(
          color: state.isFocused ? AppColors.focus : null,
          radius: 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: stacked
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      name,
                      _Rocker(isOn: isOn),
                    ],
                  )
                : Row(
                    spacing: 8,
                    children: [
                      Expanded(child: name),
                      _Rocker(isOn: isOn),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _Rocker extends StatelessWidget {
  const _Rocker({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final letter = AppTextStyles.small.copyWith(
      fontWeight: FontWeight.w700,
      height: 1,
      color: isOn ? const Color(0xFFFFFFFF) : const Color(0xFFE9B5AD),
    );
    return Container(
      width: 46,
      height: 24,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.soot,
        borderRadius: BorderRadius.circular(6),
        boxShadow: isOn ? const [BoxShadow(color: Color(0x80FF5A3C), blurRadius: 6.1)] : null,
      ),
      child: DecoratedBox(
        decoration: isOn ? _lit : _dark,
        child: MediaQuery.withNoTextScaling(
          child: Row(
            children: [
              for (final mark in const ['I', 'O'])
                Expanded(
                  child: Center(child: Text(mark, style: letter)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // The shaded side is the one that is pressed in.
  static const _lit = InsetDecoration(
    radius: 3,
    gradient: LinearGradient(colors: [Color(0xFFFF7D5C), Color(0xFFFF4E34), Color(0xFFD93A22)]),
    insets: [
      BoxShadow(color: Color(0x66000000), offset: Offset(8, 0), blurRadius: 5.2, spreadRadius: -5),
    ],
  );
  static const _dark = InsetDecoration(
    radius: 3,
    gradient: LinearGradient(colors: [Color(0xFF5A1A13), Color(0xFF8F2A1E), Color(0xFF7A2318)]),
    insets: [
      BoxShadow(color: Color(0x59FFFFFF), offset: Offset(-8, 0), blurRadius: 5.2, spreadRadius: -5),
    ],
  );
}
