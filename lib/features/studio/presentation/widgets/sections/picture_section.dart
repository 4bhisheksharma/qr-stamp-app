import 'package:flutter/widgets.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/picture_tiles.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_layout.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_panel.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_slider.dart';

class PictureSection extends StatelessWidget {
  const PictureSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionPanel(
      section: StudioSection.picture,
      children: [
        PictureTiles(),
        SettingList(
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
