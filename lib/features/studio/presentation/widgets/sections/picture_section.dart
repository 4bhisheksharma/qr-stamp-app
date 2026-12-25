import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/widgets/picture_tile.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_layout.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_panel.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_slider.dart';

class PictureSection extends StatelessWidget {
  const PictureSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPanel(
      section: StudioSection.picture,
      children: [
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Picture',
          child: Row(
            spacing: 8,
            children: [
              for (final sample in SamplePicture.values)
                Expanded(
                  child: _StampPictureTile(
                    label: sample.label,
                    picture: SampleStampPicture(sample),
                  ),
                ),
            ],
          ),
        ),
        const SettingList(
          children: [
            SettingSlider(NumberField.zoom),
            SettingSlider(NumberField.panX),
            SettingSlider(NumberField.panY),
            SettingSlider(NumberField.brightness),
            SettingSlider(NumberField.contrast),
            SettingSlider(NumberField.saturation),
          ],
        ),
      ],
    );
  }
}

class _StampPictureTile extends StatefulWidget {
  const _StampPictureTile({required this.label, required this.picture});

  final String label;
  final StampPicture picture;

  @override
  State<_StampPictureTile> createState() => _StampPictureTileState();
}

class _StampPictureTileState extends State<_StampPictureTile> {
  late final Future<ui.Image> _image = context.read<PictureRepository>().load(widget.picture);

  @override
  Widget build(BuildContext context) {
    final isChosen = context.select(
      (StudioBloc bloc) => bloc.state.settings.picture == widget.picture,
    );
    return FutureBuilder(
      future: _image,
      builder: (context, loading) => PictureTile(
        label: widget.label,
        picture: loading.data,
        isChosen: isChosen,
        height: WindowScope.of(context).metrics.tile,
        onPressed: () => context.changeStamp((stamp) => stamp.copyWith(picture: widget.picture)),
      ),
    );
  }
}
