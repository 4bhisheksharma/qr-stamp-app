import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/widgets/lever.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_card.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';
import 'package:qr_stamp/features/pictures/presentation/bloc/pictures_bloc.dart';
import 'package:qr_stamp/features/print/presentation/widgets/printed_paper.dart';
import 'package:qr_stamp/features/print/presentation/widgets/sheet_dialog.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/credit.dart';

import '../helpers/editor.dart';
import '../helpers/picture_files.dart';
import '../helpers/print_fonts.dart';

/// Every layout, at the sizes where one turns into the next.
const _windows = [
  Size(320, 548),
  Size(359, 640),
  Size(390, 844),
  Size(439, 780),
  Size(560, 700),
  Size(561, 900),
  Size(600, 960),
  Size(739, 1000),
  Size(740, 1000),
  Size(640, 360),
  Size(740, 360),
  Size(844, 390),
  Size(1023, 599),
  Size(820, 1180),
  Size(1199, 800),
  Size(1200, 600),
  Size(1366, 1024),
];

void main() {
  setUpAll(loadPrintFonts);

  for (final window in _windows) {
    testWidgets('fits ${window.width.round()} by ${window.height.round()}', (tester) async {
      final editor = Editor(tester);
      // More than the app allows, so this is the largest text it can have.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await editor.open(window);

      editor.chooser.next = await tester.runAsync(() => pictureFile(60, 40));
      Future<void> visitEveryTab() async {
        if (WindowLayout.of(window) == WindowLayout.wide) return;
        for (final tab in const ['Picture', 'Dots', 'Frame', 'Print', 'Link']) {
          await editor.openTab(tab);
        }
      }

      await visitEveryTab();
      for (final frame in FrameStyle.values) {
        editor.studio.add(
          StudioSettingsChanged(
            editor.settings.copyWith(
              link: 'https://example.com/${'long/' * 40}',
              frame: frame,
              caption: 'W' * 28,
              price: 'W' * 6,
            ),
          ),
        );
        await editor.settle();
        await visitEveryTab();
      }

      // As many pictures as the app keeps.
      for (var n = 1; n <= OwnPictureRepository.limit; n++) {
        editor.pictures.add(const PictureUploadPressed());
        await editor.waitUntil(
          'picture $n is in',
          () => editor.pictures.state.pictures.length == n,
        );
      }
      await editor.settle();
      await visitEveryTab();

      final isTabbed = WindowLayout.of(window) != WindowLayout.wide;
      if (isTabbed) await editor.openTab('Print');
      await editor.print(find.byType(Lever));
      expect(tester.getSize(control('Copy')).height, greaterThanOrEqualTo(WindowMetrics.control));
      expect(tester.getSize(find.byType(PrintedPaper)).width, greaterThan(24));
      await editor.tap(control('Sheet'));
      await editor.tap(control('Set up'));
      await editor.tap(control('Single'));
      await editor.tap(control('Full sheet'));
      await editor.tap(control('Cancel'));
      expect(find.byType(SheetDialog), findsNothing);
      await visitEveryTab();

      tester.view.viewInsets = FakeViewPadding(bottom: window.height * 0.5);
      await editor.settle();
      await visitEveryTab();
      tester.view.viewInsets = FakeViewPadding.zero;
      await editor.settle();
      await editor.tap(control('How to use'));
      final screen = Offset.zero & window;
      for (final step in GuideStep.values) {
        final card = tester.getRect(find.byType(GuideCard));
        expect(screen.expandToInclude(card), screen, reason: 'the card of $step has to fit');
        await editor.tap(control(step.isLast ? 'Done' : 'Next'));
      }
      expect(find.byType(GuideCard), findsNothing);
      await editor.tap(find.text('Privacy'));
      expect(find.text('Your privacy'), findsOneWidget);
      await editor.tap(find.text('Close'));
      // Anything that did not fit would have been reported by now.
      expect(tester.takeException(), isNull);
      await tester.pump(NoticeBloc.visibleFor);
      await editor.waitForScan();
    });
  }

  testWidgets('keeps the design when the phone is turned', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(390, 844));
    await editor.tap(find.text('Dots'));
    await editor.tap(control('Diamond'));

    editor.resize(const Size(844, 390));
    await editor.settle();
    expect(control('Diamond'), findsOneWidget);
    expect(editor.settings.shape, DotShape.diamond);
    await editor.waitForScan();
  });

  testWidgets('a field stays in view above the keyboard', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(320, 568));
    await editor.tap(find.text('Frame'));
    await editor.tap(find.byType(EditableText).last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await editor.settle();
    expect(tester.getRect(find.byType(EditableText).last).bottom, lessThanOrEqualTo(568 - 260));
    expect(find.byType(Credit), findsNothing, reason: 'the stamp needs the room more');
    await editor.waitForScan();
  });
}
