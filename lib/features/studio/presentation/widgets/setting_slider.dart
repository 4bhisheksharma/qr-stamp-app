import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/notch_clicker.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/fader.dart';
import 'package:qr_stamp/core/widgets/readout.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// One numeric setting: its name, a fader and its value. Tap the fader twice to reset it.
class SettingSlider extends StatefulWidget {
  const SettingSlider(this.field, {super.key});

  final NumberField field;

  @override
  State<SettingSlider> createState() => _SettingSliderState();
}

class _SettingSliderState extends State<SettingSlider> {
  static const double _nameWidth = 88;
  static const double _gap = 8;

  // In the compact layout, the name and value sit above the fader.
  static const double _headHeight = 18;
  static const double _trackHeight = 26;

  late final _clicker = NotchClicker(context.read<SoundPlayer>());

  NumberField get _field => widget.field;
  StudioBloc get _studio => context.read<StudioBloc>();
  double get _value => _studio.state.settings.number(_field);

  void _moveTo(double value) {
    final next = _field.snap(value);
    if (next == _value) return;
    _clicker.moveTo(_field.positionOf(next));
    _studio.add(StudioNumberAdjusted(_field, next));
  }

  void _startEdit() => _studio.add(const StudioEditSettled());

  void _step(int steps) => _moveTo(_value + steps * _field.step);

  /// One whole edit, for screen readers.
  VoidCallback _nudge(int steps) => () {
    _startEdit();
    _step(steps);
  };

  void _reset() => _studio
    ..add(StudioNumberAdjusted(_field, StampSettings.defaults.number(_field)))
    ..add(const StudioEditSettled());

  @override
  Widget build(BuildContext context) {
    final value = context.select((StudioBloc bloc) => bloc.state.settings.number(_field));
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    final isWide = layout == WindowLayout.wide;
    final name = Text(
      _field.label,
      style: AppTextStyles.label,
      maxLines: 1,
      softWrap: false,
      // The gap beside it takes the last few pixels of the longest names.
      overflow: TextOverflow.visible,
    );
    final readout = Readout(_field.format(value));
    final fader = Fader(
      position: _field.positionOf(value),
      trackHeight: isWide ? metrics.row : _trackHeight,
      onEditStart: _startEdit,
      onMoved: (position) => _moveTo(_field.valueAt(position)),
      onStepped: _step,
      onReset: _reset,
    );

    final reach = 5 * _field.step;
    return Semantics(
      container: true,
      slider: true,
      label: _field.label,
      value: _field.format(value),
      increasedValue: _field.format(_field.snap(value + reach)),
      decreasedValue: _field.format(_field.snap(value - reach)),
      onIncrease: _nudge(5),
      onDecrease: _nudge(-5),
      excludeSemantics: true,
      child: isWide
          ? SizedBox(
              height: metrics.row,
              child: Row(
                spacing: _gap,
                children: [
                  SizedBox(width: _nameWidth, child: name),
                  Expanded(child: fader),
                  readout,
                ],
              ),
            )
          : SizedBox(
              height: _headHeight + _trackHeight,
              child: Stack(
                children: [
                  Positioned.fill(child: fader),
                  // Drags that start on the name move the fader too, so there is more to hold.
                  IgnorePointer(
                    child: SizedBox(
                      height: _headHeight,
                      child: Row(
                        children: [
                          Expanded(child: name),
                          readout,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
