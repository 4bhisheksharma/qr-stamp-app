import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/widgets/app_icon.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// Puts a small remove button on the corner of its child. The button only shows while the child is
/// in use, under a mouse or reached with a keyboard, so it is never tapped by accident.
class Removable extends StatefulWidget {
  const Removable({
    required this.label,
    required this.isInUse,
    required this.onRemove,
    required this.child,
    this.overhang = 6,
    super.key,
  });

  /// What the button does, for screen readers.
  final String label;
  final bool isInUse;
  final VoidCallback onRemove;

  /// How far the button sticks out past the corner.
  final double overhang;
  final Widget child;

  @override
  State<Removable> createState() => _RemovableState();
}

class _RemovableState extends State<Removable> {
  var _isHovered = false;
  var _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            widget.child,
            if (widget.isInUse || _isHovered || _hasFocus)
              Positioned(
                top: 0,
                right: 0,
                child: _RemoveKey(
                  label: widget.label,
                  overhang: widget.overhang,
                  onPressed: widget.onRemove,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RemoveKey extends StatelessWidget {
  const _RemoveKey({required this.label, required this.overhang, required this.onPressed});

  static const double _size = 20;

  /// A larger target than the button looks.
  static const double _reach = 28;

  final String label;
  final double overhang;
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
        child: SizedBox.square(
          dimension: _reach,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -overhang,
                right: -overhang,
                child: ControlOutline(
                  color: state.isFocused ? AppColors.focus : null,
                  radius: _size / 2,
                  child: Container(
                    width: _size,
                    height: _size,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.soot,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.page, spreadRadius: 2)],
                    ),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: Color(0xFFFFFFFF)),
                      child: const AppIcon(AppIcons.close, size: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
