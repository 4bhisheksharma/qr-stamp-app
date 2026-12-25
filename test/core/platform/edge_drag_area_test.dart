import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/platform/edge_drag_area.dart';

void main() {
  testWidgets('reserves its place on screen, follows changes and gives it up', (tester) async {
    final reserved = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(EdgeDragArea.channel, (
      call,
    ) async {
      reserved.add(call.arguments);
      return null;
    });
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(800, 1200);
    addTearDown(tester.view.reset);

    Widget panel(double height) => Align(
      alignment: Alignment.bottomLeft,
      child: EdgeDragArea(child: SizedBox(height: height, width: 400)),
    );
    await tester.pumpWidget(panel(100));
    await tester.pumpWidget(panel(100));
    await tester.pumpWidget(panel(150));
    await tester.pumpWidget(const SizedBox());

    expect(reserved, [
      [0, 1000, 800, 1200],
      [0, 900, 800, 1200],
      <int>[],
    ]);
  });
}
