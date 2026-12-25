import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/graphics/svg_path.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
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

class DotsSection extends StatelessWidget {
  const DotsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final (shape, ink, spotlight) = context.select((StudioBloc bloc) {
      final stamp = bloc.state.settings;
      return (stamp.shape, stamp.ink, stamp.spotlight);
    });
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    return SectionPanel(
      section: StudioSection.dots,
      children: [
        ControlPair(
          first: LatchKeys(
            label: 'Dot shape',
            options: DotShape.values,
            value: shape,
            onChanged: (shape) => context.changeStamp((stamp) => stamp.copyWith(shape: shape)),
            faceOf: (shape) =>
                CustomPaint(size: const Size.square(16), painter: _ShapePainter(shape)),
          ),
          second: ColorSwatches(
            label: 'Ink',
            showLabel: layout == WindowLayout.wide,
            options: InkColor.values,
            value: ink,
            colorOf: (ink) => Color(ink.argb),
            onChanged: (ink) => context.changeStamp((stamp) => stamp.copyWith(ink: ink)),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SettingList(
              children: [SettingSlider(NumberField.dotSize), SettingSlider(NumberField.minDot)],
            ),
            SettingList(
              children: [
                RockerSwitch(
                  label: 'Spotlight',
                  height: metrics.row,
                  isOn: spotlight,
                  onChanged: (isOn) =>
                      context.changeStamp((stamp) => stamp.copyWith(spotlight: isOn)),
                ),
              ],
            ),
            if (spotlight)
              const Entrance(
                duration: Duration(milliseconds: 200),
                from: Offset(0, -6),
                child: SettingList(
                  children: [
                    SettingSlider(NumberField.spotSize),
                    SettingSlider(NumberField.spotDots),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The dot shapes as drawn on their keys, on a 20 by 20 grid.
class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.shape);

  static final _paths = {
    DotShape.circle: parseSvgPath('M10 3a7 7 0 1 0 0 14a7 7 0 1 0 0-14Z'),
    DotShape.square: parseSvgPath(
      'M6 4h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z',
    ),
    DotShape.diamond: parseSvgPath('M10 2 18 10 10 18 2 10Z'),
    DotShape.spark: parseSvgPath(
      'M10 1Q12.2 7.8 19 10Q12.2 12.2 10 19Q7.8 12.2 1 10Q7.8 7.8 10 1Z',
    ),
  };

  final DotShape shape;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 20)
    ..drawPath(_paths[shape]!, Paint()..color = AppColors.keyText);

  @override
  bool shouldRepaint(_ShapePainter old) => old.shape != shape;
}
