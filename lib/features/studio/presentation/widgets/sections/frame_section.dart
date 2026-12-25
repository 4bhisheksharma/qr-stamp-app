import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/color_swatches.dart';
import 'package:qr_stamp/core/widgets/latch_keys.dart';
import 'package:qr_stamp/core/widgets/rocker_switch.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_layout.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_panel.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_slider.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_text.dart';

class FrameSection extends StatelessWidget {
  const FrameSection({super.key});

  @override
  Widget build(BuildContext context) {
    final (frame, paper) = context.select((StudioBloc bloc) {
      final stamp = bloc.state.settings;
      return (stamp.frame, stamp.paper);
    });
    return SectionPanel(
      section: StudioSection.frame,
      children: [
        LatchKeys(
          label: 'Frame style',
          options: FrameStyle.values,
          value: frame,
          onChanged: (frame) => context.changeStamp((stamp) => stamp.copyWith(frame: frame)),
        ),
        ControlPair(
          first: ColorSwatches(
            label: 'Paper',
            showLabel: WindowScope.of(context).layout == WindowLayout.wide,
            options: PaperColor.values,
            value: paper,
            colorOf: (paper) => Color(paper.argb),
            onChanged: (paper) => context.changeStamp((stamp) => stamp.copyWith(paper: paper)),
          ),
          second: frame == FrameStyle.stamp ? const SettingSlider(NumberField.perforation) : null,
        ),
        if (frame != FrameStyle.bare) const _FrameWords(),
      ],
    );
  }
}

/// Everything printed below the code.
class _FrameWords extends StatelessWidget {
  const _FrameWords();

  static const double _gap = 10;
  static const double _priceWidth = 92;

  @override
  Widget build(BuildContext context) {
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    // A phone on its side has no height for another row, so the switch stands beside the words.
    final isSideways = layout == WindowLayout.sideways;
    final watermark = RockerSwitch(
      label: 'Watermark',
      height: metrics.row,
      stacked: isSideways,
      isOn: context.select((StudioBloc bloc) => bloc.state.settings.watermark),
      onChanged: (isOn) => context.changeStamp((stamp) => stamp.copyWith(watermark: isOn)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.gap < _gap ? metrics.gap : _gap,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            Expanded(
              child: SettingText(WordField.caption, maxLines: SectionPanel.textLinesOf(context)),
            ),
            SizedBox(
              width: _priceWidth,
              child: SettingText(
                WordField.price,
                hint: 'Optional',
                hintStyle: AppTextStyles.label.copyWith(fontSize: 11),
              ),
            ),
            if (isSideways) watermark,
          ],
        ),
        if (!isSideways) watermark,
      ],
    );
  }
}
