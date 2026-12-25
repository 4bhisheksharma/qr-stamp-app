import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/graphics/inset_decoration.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/app_icon.dart';
import 'package:qr_stamp/core/widgets/icon_motion.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

enum PushKeyStyle {
  /// Grey, for most buttons.
  plain,

  /// Red, for the main action.
  primary,
}

/// A mechanical push key that travels down when pressed.
class PushKey extends StatelessWidget {
  const PushKey({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconMotion,
    this.text,
    this.style = PushKeyStyle.plain,
    this.sound = SoundEffect.key,
    this.height = 42,
    this.padding = 12,
    this.autofocus = false,
    super.key,
  }) : assert(icon != null || text != null, 'A key needs something on it.'),
       _travel = 3,
       _radius = 7,
       _iconSize = 18;

  /// A flatter key, for use beside other text.
  const PushKey.small({
    required this.label,
    required this.onPressed,
    required String this.text,
    this.icon,
    super.key,
  }) : iconMotion = null,
       style = PushKeyStyle.plain,
       sound = SoundEffect.key,
       height = 26,
       padding = 9,
       autofocus = false,
       _travel = 2,
       _radius = 5,
       _iconSize = 13;

  /// What the key does, for screen readers and for a long press.
  final String label;
  final VoidCallback? onPressed;
  final AppIcons? icon;
  final IconMotion? iconMotion;
  final String? text;
  final PushKeyStyle style;

  /// Null for a key that makes its sound in some other way.
  final SoundEffect? sound;

  /// Includes the coloured edge below the key.
  final double height;
  final double padding;

  /// Whether a keyboard starts here when a dialog opens.
  final bool autofocus;
  final double _travel;
  final double _radius;
  final double _iconSize;

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    final isEnabled = onPressed != null;
    final isPrimary = style == PushKeyStyle.primary;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Pressable(
        autofocus: autofocus,
        onPressed: isEnabled
            ? () {
                if (sound case final sound?) context.read<SoundPlayer>().play(sound);
                onPressed();
              }
            : null,
        builder: (context, state) => Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: ControlOutline(
            color: state.isFocused ? AppColors.focus : null,
            radius: _radius,
            child: Opacity(
              opacity: isPrimary && !isEnabled ? 0.5 : 1,
              child: Container(
                height: height - _travel,
                margin: EdgeInsets.only(bottom: _travel),
                padding: EdgeInsets.symmetric(horizontal: padding),
                transform: Matrix4.translationValues(0, state.travel * (_travel - 1), 0),
                decoration: _face(isPrimary, _travel + (1 - _travel) * state.travel),
                child: DefaultTextStyle.merge(
                  style: AppTextStyles.button.copyWith(
                    color: switch (style) {
                      PushKeyStyle.primary => const Color(0xFFFFFFFF),
                      PushKeyStyle.plain when isEnabled => AppColors.keyText,
                      PushKeyStyle.plain => AppColors.keyTextOff,
                    },
                  ),
                  maxLines: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 7,
                    children: [
                      if (icon case final icon?)
                        if (iconMotion case final motion?)
                          MovingIcon(
                            motion: motion,
                            isHeld: state.isHeld,
                            child: AppIcon(icon, size: _iconSize),
                          )
                        else
                          AppIcon(icon, size: _iconSize),
                      if (text case final text?) Text(text),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [edge] is how much of the key's side is still showing below it.
  Decoration _face(bool isPrimary, double edge) => InsetDecoration(
    radius: _radius,
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isPrimary
          ? const [AppColors.tomatoTop, AppColors.tomatoBottom]
          : const [AppColors.keyTop, AppColors.keyBottom],
    ),
    shadows: [
      BoxShadow(color: const Color(0x33000000), offset: Offset(0, edge + 2), blurRadius: 2.6),
      if (!isPrimary) const BoxShadow(color: Color(0x29211A20), spreadRadius: 1),
      BoxShadow(
        color: isPrimary ? AppColors.tomatoEdge : AppColors.keyEdge,
        offset: Offset(0, edge),
      ),
    ],
    insets: [
      BoxShadow(
        color: isPrimary ? const Color(0x59FFFFFF) : const Color(0xFFFFFFFF),
        offset: const Offset(0, 1),
      ),
    ],
  );
}
