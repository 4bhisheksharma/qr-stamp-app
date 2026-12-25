import 'dart:ui';

/// How the editor arranges itself, using the same rules as the website's stylesheet.
enum WindowLayout {
  /// Panels on both sides of the stamp.
  wide,

  /// One group of settings at a time below the stamp, chosen by tab.
  compact,

  /// A phone on its side: the stamp on the left, one group of settings on the right.
  sideways;

  factory WindowLayout.of(Size window) {
    if (window.height < 600 && window.width >= 640) return sideways;
    if (window.width < 1200 || window.height < 600) return compact;
    return wide;
  }
}

/// Sizes that shrink on short windows, so the editor always fits on one screen.
class WindowMetrics {
  const WindowMetrics._({
    required this.row,
    required this.tile,
    required this.gap,
    required this.padding,
    required this.printBay,
  });

  factory WindowMetrics.of(Size window) => switch (window.height) {
    > 780 => _tall,
    >= 600 && <= 660 => _snug,
    _ => _short,
  };

  static const _tall = WindowMetrics._(row: 30, tile: 56, gap: 12, padding: 18, printBay: 166);
  static const _short = WindowMetrics._(row: 26, tile: 48, gap: 9, padding: 11, printBay: 132);
  static const _snug = WindowMetrics._(row: 24, tile: 48, gap: 5, padding: 8, printBay: 132);

  /// Height of buttons and fields. Always large enough for a finger.
  static const double control = 42;

  /// Height of one slider or switch.
  final double row;

  /// Side of a picture tile.
  final double tile;

  /// Space between controls.
  final double gap;

  /// Space around a group of settings.
  final double padding;

  /// Height of the print slot and lever.
  final double printBay;
}
