import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/paper_background.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_view.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Stands in for the editor until it is built. It shows the stamp and the scan check at work.
class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final artwork = context.select((ArtworkBloc bloc) => bloc.state.artwork);
    final scan = context.select((ScanBloc bloc) => bloc.state.status);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: PaperBackground(
          texture: context.read<PaperTexture>(),
          child: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Column(
              spacing: 8,
              children: [
                Expanded(child: artwork == null ? const SizedBox() : StampView(artwork: artwork)),
                Text(scan.title, style: AppTextStyles.button),
                const _TestSliders(),
                const _Actions(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TestSliders extends StatelessWidget {
  const _TestSliders();

  @override
  Widget build(BuildContext context) {
    final studio = context.watch<StudioBloc>();
    return Row(
      children: [
        for (final field in const [NumberField.zoom, NumberField.brightness, NumberField.dotSize])
          Expanded(
            child: Slider(
              min: field.min,
              max: field.max,
              value: studio.state.settings.number(field),
              onChanged: (value) => studio.add(StudioNumberAdjusted(field, field.snap(value))),
              onChangeEnd: (_) => studio.add(const StudioEditSettled()),
            ),
          ),
      ],
    );
  }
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
          onPressed: () => sound.add(const SoundToggled()),
          child: Text(sound.state.enabled ? 'Sound on' : 'Sound off'),
        ),
      ],
    );
  }
}
