import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_card.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_highlight.dart';
import 'package:qr_stamp/features/print/presentation/widgets/print_bay.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_stage.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_deck.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/dots_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/frame_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/link_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/picture_section.dart';

import '../helpers/editor.dart';
import '../helpers/print_fonts.dart';

const _panels = {
  GuideStep.link: LinkSection,
  GuideStep.picture: PictureSection,
  GuideStep.dots: DotsSection,
  GuideStep.frame: FrameSection,
  GuideStep.preview: StampStage,
  GuideStep.print: PrintBay,
};

void main() {
  setUpAll(loadPrintFonts);

  Rect lit(WidgetTester tester) => tester.widget<GuideHighlight>(find.byType(GuideHighlight)).lit;

  for (final window in const [Size(390, 844), Size(844, 390), Size(1366, 1024)]) {
    testWidgets('points at each part at ${window.width.round()} wide', (tester) async {
      final editor = Editor(tester);
      await editor.open(window);
      await editor.tap(control('How to use'));
      for (final step in GuideStep.values) {
        expect(find.text('Step ${step.index + 1} of 6'), findsOneWidget);
        expect(find.text(step.title), findsOneWidget);
        // Finders skip hidden tabs, so this also shows that the right one is open.
        final isInDeck = window.width < 1200 && step != GuideStep.preview;
        expect(find.byType(_panels[step]!), findsOneWidget);
        expect(lit(tester), tester.getRect(find.byType(isInDeck ? SectionDeck : _panels[step]!)));
        final covered = lit(tester).intersect(tester.getRect(find.byType(GuideCard)));
        if (step != GuideStep.preview) {
          expect(covered.width <= 0 || covered.height <= 0, isTrue, reason: '$step is covered');
        }
        await editor.tap(control(step.isLast ? 'Done' : 'Next'));
      }
      expect(find.byType(GuideCard), findsNothing);
      expect(editor.settings, StampSettings.defaults);
      await editor.waitForScan();
    });
  }

  testWidgets('goes back, and can be left at any time', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(390, 844));
    await editor.tap(control('How to use'));
    expect(control('Back'), findsNothing);
    await editor.tap(control('Next'));
    await editor.tap(control('Back'));
    expect(find.text('Step 1 of 6'), findsOneWidget);

    await editor.tap(find.text('Skip'));
    expect(find.byType(GuideCard), findsNothing);

    await editor.tap(control('How to use'));
    await tester.binding.handlePopRoute();
    await editor.settle();
    expect(find.byType(GuideCard), findsNothing);
  });

  testWidgets('works from a keyboard', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(1366, 1024));
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await editor.settle();
    }

    await editor.tap(control('How to use'));
    await press(LogicalKeyboardKey.enter);
    expect(find.text('Step 2 of 6'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowRight);
    expect(find.text('Step 3 of 6'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowLeft);
    expect(find.text('Step 2 of 6'), findsOneWidget);
    await press(LogicalKeyboardKey.escape);
    expect(find.byType(GuideCard), findsNothing);
  });

  testWidgets('follows the screen when the phone is turned', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(390, 844));
    await editor.tap(control('How to use'));
    editor.resize(const Size(844, 390));
    await editor.settle();
    expect(lit(tester), tester.getRect(find.byType(SectionDeck)));
    await editor.waitForScan();
  });

  testWidgets('keeps the keyboard away while it is open and afterwards', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(390, 844));
    await tester.showKeyboard(find.byType(EditableText).first);
    expect(tester.testTextInput.isVisible, isTrue);
    await editor.tap(control('How to use'));
    expect(tester.testTextInput.isVisible, isFalse);
    await editor.tap(find.text('Skip'));
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
