import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';

void main() {
  test('chooses the same layout as the website at each window size', () {
    final expected = {
      const Size(1440, 900): WindowLayout.wide,
      const Size(1200, 600): WindowLayout.wide,
      const Size(1199, 900): WindowLayout.compact,
      const Size(768, 1024): WindowLayout.compact,
      const Size(390, 664): WindowLayout.compact,
      const Size(639, 400): WindowLayout.compact,
      const Size(844, 340): WindowLayout.sideways,
      const Size(1440, 599): WindowLayout.sideways,
    };
    for (final MapEntry(key: window, value: layout) in expected.entries) {
      expect(WindowLayout.of(window), layout, reason: '$window');
    }
  });

  test('gives rows less height on short windows', () {
    double row(double height) => WindowMetrics.of(Size(1280, height)).row;
    expect([row(900), row(780), row(661), row(660), row(599)], [30, 26, 26, 24, 26]);
  });
}
