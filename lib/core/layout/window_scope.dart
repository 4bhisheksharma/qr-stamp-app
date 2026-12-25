import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';

/// Tells every control which layout it is in, so each one can fit itself to it.
class WindowScope extends InheritedWidget {
  WindowScope({required this.window, required super.child, super.key})
    : layout = WindowLayout.of(window),
      metrics = WindowMetrics.of(window);

  /// The part of the screen that nothing covers. The on-screen keyboard does not count.
  final Size window;
  final WindowLayout layout;
  final WindowMetrics metrics;

  static WindowScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WindowScope>()!;

  @override
  bool updateShouldNotify(WindowScope old) => old.window != window;
}
