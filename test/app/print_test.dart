import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/widgets/lever.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';
import 'package:qr_stamp/features/print/presentation/widgets/printed_paper.dart';
import 'package:qr_stamp/features/print/presentation/widgets/sheet_dialog.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

import '../helpers/editor.dart';
import '../helpers/print_fonts.dart';

void main() {
  const phone = Size(390, 844);
  final lever = find.byType(Lever);
  setUpAll(() async {
    registerFallbackValue(SoundEffect.key);
    await loadPrintFonts();
  });

  Future<Editor> openPrinter(WidgetTester tester) async {
    final editor = Editor(tester);
    await editor.open(phone);
    await editor.openTab('Print');
    return editor;
  }

  testWidgets('prints a PNG, saves it and copies it', (tester) async {
    final editor = await openPrinter(tester);
    expect(find.text('Pull the lever to print'), findsOneWidget);
    expect(control('Reset print'), findsOneWidget);

    clearInteractions(editor.player);
    await editor.tap(lever);
    verify(() => editor.player.play(SoundEffect.printer)).called(1);
    verifyNoMoreInteractions(editor.player);
    expect(find.text('Printing'), findsNWidgets(2), reason: 'in the tray and on the lever');
    await editor.tap(lever);
    verifyNever(() => editor.player.play(any()));
    await editor.waitUntil('it is printed', () => editor.printer.state is PrinterDone);
    expect(control('Printed. Your PNG is ready to download.'), findsOneWidget);

    await editor.tap(control('Download PNG'));
    await editor.waitForNotice('Saved to your photos');
    expect(editor.delivery.saved.single.fullName, 'qr-stamp-dare-you-to-scan.png');
    await editor.tap(control('Copy'));
    await editor.waitForNotice('Copied to clipboard');
    expect(editor.delivery.copied.single, editor.delivery.saved.single);
  });

  testWidgets('keeps the paper as it was printed when the design changes', (tester) async {
    final editor = await openPrinter(tester);
    await editor.print(lever);
    final printed = tester.widget<PrintedPaper>(find.byType(PrintedPaper)).artwork;
    editor.studio.add(StudioSettingsChanged(editor.settings.copyWith(link: 'other')));
    await editor.settle();
    await editor.waitForScan();
    expect(tester.widget<PrintedPaper>(find.byType(PrintedPaper)).artwork, printed);
  });

  testWidgets('prints an SVG, which has no size to choose', (tester) async {
    final editor = await openPrinter(tester);
    await editor.tap(control('SVG'));
    clearInteractions(editor.player);
    await editor.tap(control('4x'));
    verifyNever(() => editor.player.play(any()));
    await editor.print(lever);
    expect(control('Copy'), findsNothing);
    await editor.tap(control('Download SVG'));
    await editor.waitForNotice('Saved your SVG');
    expect(editor.delivery.saved.single.type, PrintedFileType.svg);
  });

  testWidgets('sets up a sheet before printing it', (tester) async {
    final editor = await openPrinter(tester);
    await editor.tap(control('Sheet'));
    await editor.tap(control('Set up'));
    expect(find.textContaining('20 on the page.'), findsOneWidget);
    expect(find.textContaining('print very small'), findsNothing);
    await editor.tap(control('2.5 cm'));
    expect(find.textContaining('print very small'), findsOneWidget);
    await editor.tap(control('Cancel'));
    expect(find.byType(SheetDialog), findsNothing);
    expect(editor.printer.state, const PrinterReady());

    // The choices are still there.
    await editor.tap(control('Set up'));
    await editor.tap(control('Single'));
    expect(find.textContaining('One piece'), findsOneWidget);
    expect(control('Cut marks'), findsNothing);
    await editor.print(control('Print sheet'));
    expect(
      editor.printer.state.job!.settings,
      const PrintSettings(
        format: PrintFormat.sheet,
        sheet: SheetSettings(kind: SheetKind.single, width: PieceWidth.small),
      ),
    );
    await editor.tap(control('Download PDF'));
    await editor.waitForNotice('Saved your PDF');
    expect(editor.delivery.saved.single.fullName, endsWith('.pdf'));
  });

  testWidgets('undo leaves the print settings alone, and waits while a sheet is set up', (
    tester,
  ) async {
    final editor = await openPrinter(tester);
    editor.studio.add(StudioSettingsChanged(editor.settings.copyWith(link: 'other')));
    await editor.tap(control('Sheet'));
    await editor.tap(control('Set up'));
    Future<void> pressUndo() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await editor.settle();
    }

    await pressUndo();
    expect(editor.settings.link, 'other');
    await editor.tap(control('Cancel'));
    await pressUndo();
    expect(editor.settings.link, isNot('other'));
    expect(control('Set up'), findsOneWidget);
    await editor.waitForScan();
  });

  testWidgets('has nothing to print without a link', (tester) async {
    final editor = await openPrinter(tester);
    editor.studio.add(StudioSettingsChanged(editor.settings.copyWith(link: '')));
    await editor.settle();
    await editor.waitForScan();
    await editor.tap(lever);
    expect(editor.printer.state, const PrinterReady());
  });
}
