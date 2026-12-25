import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/constants/app_assets.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Stands in for the editor until it is built. It shows that the fonts, colours, sounds and blocs
/// work together.
class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.select((StudioBloc bloc) => bloc.state.settings);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                spacing: 16,
                children: [
                  SvgPicture.asset(AppAssets.logo, width: 72, height: 72),
                  const Text(AppInfo.name, style: AppTextStyles.brand),
                  Text(settings.caption, style: AppTextStyles.button),
                  Text(
                    _describe(settings),
                    style: AppTextStyles.label,
                    textAlign: TextAlign.center,
                  ),
                  const _Actions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _describe(StampSettings settings) => [
    switch (settings.picture) {
      SampleStampPicture(:final sample) => sample.label,
      OwnStampPicture() => 'Your picture',
    },
    settings.shape.label,
    settings.ink.label,
    settings.paper.label,
    settings.frame.label,
  ].join(' · ');
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final studio = context.watch<StudioBloc>();
    final sound = context.watch<SoundBloc>();
    final player = context.read<SoundPlayer>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton(
          onPressed: () {
            player.play(SoundEffect.shuffle);
            studio.add(const StudioShuffled());
          },
          child: const Text('Shuffle'),
        ),
        OutlinedButton(
          onPressed: studio.state.canUndo
              ? () {
                  player.play(SoundEffect.key);
                  studio.add(const StudioUndone());
                }
              : null,
          child: const Text('Undo'),
        ),
        OutlinedButton(
          onPressed: () => player.play(SoundEffect.printer),
          child: const Text('Printer sound'),
        ),
        OutlinedButton(
          onPressed: () => sound.add(const SoundToggled()),
          child: Text(sound.state.enabled ? 'Sound on' : 'Sound off'),
        ),
      ],
    );
  }
}
