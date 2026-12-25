import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';

/// Sliders and switches: one column beside the stamp, two in the compact layouts.
class SettingList extends StatelessWidget {
  const SettingList({required this.children, super.key});

  static const double _columnGap = 20;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final columns = WindowScope.of(context).layout == WindowLayout.wide ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var first = 0; first < children.length; first += columns)
          Row(
            spacing: _columnGap,
            children: [
              for (var i = first; i < first + columns; i++)
                Expanded(child: i < children.length ? children[i] : const SizedBox()),
            ],
          ),
      ],
    );
  }
}

/// Two related controls: stacked beside the stamp, side by side in the compact layouts.
class ControlPair extends StatelessWidget {
  const ControlPair({required this.first, this.second, super.key});

  static const double _gap = 20;

  final Widget first;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    if (layout == WindowLayout.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.gap,
        children: [first, ?second],
      );
    }
    return Row(
      spacing: _gap,
      children: [
        Expanded(child: first),
        Expanded(child: second ?? const SizedBox()),
      ],
    );
  }
}
