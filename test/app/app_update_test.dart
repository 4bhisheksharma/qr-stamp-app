import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';

import '../helpers/editor.dart';
import '../helpers/print_fonts.dart';

void main() {
  setUpAll(loadPrintFonts);
  final offer = find.textContaining('A new version is ready.');

  testWidgets('offers a new version, and installs it when asked', (tester) async {
    final editor = Editor(tester);
    editor.updater.status = UpdateStatus.available;
    // The narrowest screen, with the largest text.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await editor.open(const Size(320, 548));
    expect(offer, findsOneWidget);

    await editor.tap(control('Update'));
    expect(editor.updater.calls, ['check', 'download', 'install']);
    expect(offer, findsNothing);
  });

  testWidgets('can be left for later', (tester) async {
    final editor = Editor(tester);
    editor.updater.status = UpdateStatus.downloaded;
    await editor.open(const Size(1366, 1024));
    await editor.tap(control('Later'));
    expect(offer, findsNothing);
    expect(editor.updater.calls, ['check']);
  });
}
