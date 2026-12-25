import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/constants/app_assets.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/app_icon.dart';
import 'package:qr_stamp/core/widgets/icon_motion.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_dialog.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/small_print.dart';

/// The name of the app, and the buttons that act on the whole design.
class StudioHeader extends StatelessWidget {
  const StudioHeader({super.key});

  static const double _keyHeight = 38;

  static double heightOf(WindowLayout layout) => layout == WindowLayout.wide ? 56 : 50;

  static void _openGuide(BuildContext context) {
    final sections = context.read<SectionBloc>();
    unawaited(
      showGuide(
        context,
        onStep: (step) {
          if (step.section case final section?) sections.add(SectionOpened(section));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final WindowScope(:layout, :window) = WindowScope.of(context);
    final width = window.width;
    final isSideways = layout == WindowLayout.sideways;
    // A phone on its side also shows the credit up here.
    final hasWords = width >= (isSideways ? 1024 : 740);
    final hasName = width >= (isSideways ? 740 : 440);
    final isTight = width <= 560;
    final padding = isTight ? 9.0 : 12.0;

    final (canUndo, canRedo) = context.select(
      (StudioBloc bloc) => (bloc.state.canUndo, bloc.state.canRedo),
    );
    final hasSound = context.select((SoundBloc bloc) => bloc.state.enabled);
    final studio = context.read<StudioBloc>();
    return Container(
      height: heightOf(layout),
      padding: EdgeInsets.symmetric(horizontal: layout == WindowLayout.wide ? 18 : 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        spacing: isTight ? 7 : 8,
        children: [
          SvgPicture.asset(AppAssets.logo, width: 26, height: 26, excludeFromSemantics: true),
          if (hasName)
            Semantics(
              header: true,
              child: Text(
                AppInfo.name,
                style: AppTextStyles.brand.copyWith(fontSize: isTight ? 15 : null),
              ),
            ),
          Expanded(
            child: isSideways
                ? const Padding(
                    padding: EdgeInsets.only(left: 10),
                    child: Align(alignment: Alignment.centerLeft, child: SmallPrint()),
                  )
                : const SizedBox(),
          ),
          PushKey(
            label: 'How to use',
            icon: AppIcons.help,
            height: _keyHeight,
            padding: padding,
            onPressed: () => _openGuide(context),
          ),
          PushKey(
            label: hasSound ? 'Turn sound off' : 'Turn sound on',
            icon: hasSound ? AppIcons.soundOn : AppIcons.soundOff,
            // The bloc plays it, because it knows when the sound is back on.
            sound: null,
            height: _keyHeight,
            padding: padding,
            onPressed: () => context.read<SoundBloc>().add(const SoundToggled()),
          ),
          PushKey(
            label: 'Undo',
            icon: AppIcons.undo,
            iconMotion: IconMotion.back,
            height: _keyHeight,
            padding: padding,
            onPressed: canUndo ? () => studio.add(const StudioUndone()) : null,
          ),
          PushKey(
            label: 'Redo',
            icon: AppIcons.redo,
            iconMotion: IconMotion.forward,
            height: _keyHeight,
            padding: padding,
            onPressed: canRedo ? () => studio.add(const StudioRedone()) : null,
          ),
          PushKey(
            label: 'Reset all, but keep the link',
            icon: AppIcons.reset,
            iconMotion: IconMotion.spin,
            text: hasWords ? 'Reset all' : null,
            height: _keyHeight,
            padding: padding,
            onPressed: () => studio.add(const StudioRestarted()),
          ),
          PushKey(
            label: 'Shuffle the look',
            icon: AppIcons.shuffle,
            iconMotion: IconMotion.shake,
            text: hasWords ? 'Shuffle' : null,
            style: PushKeyStyle.primary,
            sound: SoundEffect.shuffle,
            height: _keyHeight,
            padding: padding,
            onPressed: () => studio.add(const StudioShuffled()),
          ),
        ],
      ),
    );
  }
}
