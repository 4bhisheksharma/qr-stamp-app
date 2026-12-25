import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/layout/place_beside.dart';

void main() {
  const card = Size(300, 180);
  const desktop = Rect.fromLTWH(0, 0, 1440, 900);
  const phone = Rect.fromLTWH(0, 0, 390, 664);

  test('sits to the right of a left panel, and to the left of a right panel', () {
    const panel = Rect.fromLTWH(0, 60, 296, 200);
    expect(placeBeside(panel, card, desktop, 12), const Offset(308, 70));
    expect(placeBeside(panel.translate(1144, 0), card, desktop, 12).dx, 832);
  });

  test('goes above a panel that fills the width of a phone', () {
    const panel = Rect.fromLTWH(0, 420, 390, 210);
    expect(placeBeside(panel, card, phone, 12), const Offset(45, 228));
  });

  test('covers only the edge of a target with no free side', () {
    const stage = Rect.fromLTWH(296, 56, 848, 700);
    expect(placeBeside(stage, card, desktop, 12).dx, 1440 - 300 - 12);
  });

  test('stays inside the window when nothing fits', () {
    final spot = placeBeside(phone, card, phone, 12);
    expect(spot.dx, greaterThanOrEqualTo(12));
    expect(spot.dy + card.height, lessThanOrEqualTo(664 - 12));
  });

  test('keeps clear of a camera cutout, and shows the start of a card that is too large', () {
    const window = Rect.fromLTRB(40, 24, 640, 300);
    final spot = placeBeside(const Rect.fromLTWH(340, 60, 300, 240), card, window, 12);
    expect(spot.dx, 52);
    expect(placeBeside(window, const Size(900, 400), window, 12), const Offset(52, 36));
  });
}
