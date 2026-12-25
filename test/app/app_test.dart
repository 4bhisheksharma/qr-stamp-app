import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../helpers/editor.dart';
import '../helpers/print_fonts.dart';

void main() {
  const phone = Size(390, 844);
  const tablet = Size(1366, 1024);
  const defaults = StampSettings.defaults;
  setUpAll(() async {
    registerFallbackValue(SoundEffect.key);
    await loadPrintFonts();
  });

  testWidgets('draws a stamp that scans', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);
    expect(find.text('Scans well'), findsOneWidget);
    expect(control('Preview of a QR code that opens ${AppInfo.authorUrl}'), findsOneWidget);
  });

  testWidgets('shuffles, undoes and redoes', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);

    await editor.tap(control('Shuffle the look'));
    final shuffled = editor.settings;
    expect(shuffled, isNot(defaults));
    verify(() => editor.player.play(SoundEffect.shuffle)).called(1);

    await editor.tap(control('Undo'));
    expect(editor.settings, defaults);
    await editor.tap(control('Redo'));
    expect(editor.settings, shuffled);
    verify(() => editor.player.play(SoundEffect.key)).called(2);
    await editor.waitForScan();
  });

  testWidgets('every choice changes the design and makes its sound', (tester) async {
    final editor = Editor(tester);
    await editor.open(tablet);

    await editor.tap(control('Fine'));
    await editor.tap(control('Bloom'));
    await editor.tap(control('Spark'));
    await editor.tap(control('Navy'));
    await editor.tap(control('Card'));
    await editor.tap(control('Rose'));
    verify(() => editor.player.play(SoundEffect.latch)).called(6);
    final now = editor.settings;
    expect(
      (now.detail, now.shape, now.ink, now.frame, now.paper),
      (CodeDetail.fine, DotShape.spark, InkColor.navy, FrameStyle.card, PaperColor.rose),
    );
    expect(now.picture, isNot(defaults.picture));

    // A key that is already down stays quiet.
    await editor.tap(control('Card'));
    verifyNever(() => editor.player.play(SoundEffect.latch));

    await editor.tap(control('Watermark'));
    await editor.tap(control('Spotlight'));
    verify(() => editor.player.play(SoundEffect.rocker)).called(2);
    expect((editor.settings.watermark, editor.settings.spotlight), (false, false));
    expect(control('Spot size'), findsNothing);
    await editor.waitForScan();
  });

  testWidgets('each section resets on its own, and all of them reset together', (tester) async {
    final editor = Editor(tester);
    await editor.open(tablet);
    await editor.tap(control('Navy'));
    await editor.tap(control('Rose'));
    await tester.enterText(find.byType(EditableText).first, 'https://example.com');
    await editor.settle();

    await editor.tap(control('Reset dots'));
    expect((editor.settings.ink, editor.settings.paper), (defaults.ink, PaperColor.rose));

    await editor.tap(control('Reset all, but keep the link'));
    expect(editor.settings, defaults.copyWith(link: 'https://example.com'));

    await editor.tap(control('Undo'));
    expect(editor.settings.paper, PaperColor.rose);
    await editor.waitForScan();
  });

  testWidgets('says what is wrong with the link', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);

    await tester.enterText(find.byType(EditableText).first, 'x' * 1300);
    await editor.waitForScan();
    expect(find.text('This is too long for one code. Shorten it.'), findsOneWidget);
    expect(find.text('Too much text'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '');
    await editor.waitForScan();
    expect(editor.result, isA<StampWithoutLink>());
    expect(find.text('Add a link to start'), findsOneWidget);
  });

  testWidgets('typing is one undo step, and the field follows undo', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);
    await editor.tap(find.text('Frame'));
    final caption = find.byType(EditableText).hitTestable().first;

    await tester.enterText(caption, 'Hel');
    await tester.enterText(caption, 'Hello');
    await editor.settle();
    expect(editor.settings.caption, 'Hello');

    await editor.tap(control('Undo'));
    expect(editor.settings, defaults);
    expect(tester.widget<EditableText>(caption).controller.text, defaults.caption);
    await editor.waitForScan();
  });

  testWidgets('undoes from a keyboard, also after typing', (tester) async {
    final editor = Editor(tester);
    await editor.open(tablet);
    await editor.tap(control('Navy'));

    Future<void> press(LogicalKeyboardKey key, {bool shift = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await editor.settle();
    }

    await press(LogicalKeyboardKey.keyZ);
    expect(editor.settings.ink, defaults.ink);
    await press(LogicalKeyboardKey.keyZ, shift: true);
    expect(editor.settings.ink, InkColor.navy);

    await tester.enterText(find.byType(EditableText).at(1), 'Hello');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await editor.settle();
    await press(LogicalKeyboardKey.keyZ);
    expect(editor.settings.caption, defaults.caption);
    expect(editor.settings.ink, InkColor.navy);
    await editor.waitForScan();
  });

  testWidgets('turns the sound off and on', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);

    await editor.tap(control('Turn sound off'));
    verify(() => editor.player.setMuted(muted: true)).called(1);
    verifyNever(() => editor.player.play(any()));

    await editor.tap(control('Turn sound on'));
    verifyInOrder([
      () => editor.player.setMuted(muted: false),
      () => editor.player.play(SoundEffect.key),
    ]);
    expect(control('Turn sound off'), findsOneWidget);
  });

  testWidgets('names every control for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    final editor = Editor(tester);
    await editor.open(phone);
    for (final tab in const ['Picture', 'Dots', 'Frame', 'Print', 'Link']) {
      await editor.openTab(tab);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });

  testWidgets('holds still for people who ask for less movement', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final editor = Editor(tester);
    await editor.open(phone);
    // With a stamp being tested, nothing pulses or slides, so nothing asks for another frame.
    await tester.tap(find.text('Dots'));
    await tester.pumpAndSettle();
    expect(control('Diamond'), findsOneWidget);
  });
}
