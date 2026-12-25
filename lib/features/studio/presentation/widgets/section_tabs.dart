import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/reset_key.dart';

/// Chooses the group of controls to show, and resets it.
class SectionTabs extends StatelessWidget {
  const SectionTabs({required this.sections, super.key});

  final List<StudioSection> sections;

  /// The height of the whole bar, including the lines above and below it.
  static double heightOf(WindowLayout layout) => (layout == WindowLayout.sideways ? 40 : 44) + 2;

  @override
  Widget build(BuildContext context) {
    final active = context.watch<SectionBloc>().state;
    final layout = WindowScope.of(context).layout;
    const line = BorderSide(color: AppColors.line);
    return Container(
      height: heightOf(layout),
      decoration: const BoxDecoration(
        border: Border(top: line, bottom: line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final section in sections)
                      Expanded(child: _Tab(section, isActive: section == active)),
                  ],
                ),
                _Marker(position: sections.indexOf(active), count: sections.length),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 12),
            child: ResetKey(active, iconOnly: true),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.section, {required this.isActive});

  final StudioSection section;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final isNarrow = WindowScope.of(context).window.width < 360;
    return Pressable(
      onPressed: () {
        context.read<SoundPlayer>().play(SoundEffect.key);
        context.read<SectionBloc>().add(SectionOpened(section));
      },
      builder: (context, state) => Semantics(
        button: true,
        selected: isActive,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: state.isFocused ? Border.all(color: AppColors.focus, width: 2) : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 160),
                style: (isActive ? AppTextStyles.button : AppTextStyles.label).copyWith(
                  fontSize: isNarrow ? 11 : null,
                ),
                child: Text(section.label, maxLines: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glides to the active tab.
class _Marker extends StatelessWidget {
  const _Marker({required this.position, required this.count});

  final int position;
  final int count;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedAlign(
        duration: AppMotion.duration(context, const Duration(milliseconds: 220)),
        curve: const Cubic(0.3, 0.9, 0.3, 1),
        alignment: Alignment(position / (count - 1) * 2 - 1, 1),
        child: FractionallySizedBox(
          widthFactor: 1 / count,
          child: const SizedBox(height: 3, child: ColoredBox(color: AppColors.tomato)),
        ),
      ),
    );
  }
}
