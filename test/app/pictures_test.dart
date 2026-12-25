import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../helpers/editor.dart';
import '../helpers/picture_files.dart';
import '../helpers/print_fonts.dart';
import '../helpers/stamp_kit.dart';

void main() {
  const phone = Size(390, 844);
  const defaults = StampSettings.defaults;
  setUpAll(() async {
    registerFallbackValue(SoundEffect.key);
    await loadPrintFonts();
  });

  /// Drawing takes real time, which widget tests otherwise hold still.
  Future<Uint8List> file(WidgetTester tester) async =>
      (await tester.runAsync(() => pictureFile(60, 40)))!;

  testWidgets('uploads a picture, uses it, undoes that and removes it', (tester) async {
    final editor = Editor(tester);
    await editor.open(phone);
    await editor.tap(find.text('Picture'));

    editor.chooser.next = await file(tester);
    clearInteractions(editor.player);
    await editor.tap(control('Upload a picture'));
    verify(() => editor.player.play(SoundEffect.key)).called(1);
    await editor.waitForNotice('Picture loaded.');
    expect(editor.settings.picture, isA<OwnStampPicture>());
    expect(find.text('New'), findsOneWidget);
    expect(control('Remove your picture 1'), findsOneWidget);

    // On a touch screen, only the picture in use can be removed.
    await editor.tap(control('Undo'));
    expect(editor.settings, defaults);
    expect(control('Remove your picture 1'), findsNothing);
    await editor.tap(control('Your picture 1'));
    expect(editor.settings.picture, isA<OwnStampPicture>());

    await editor.tap(control('Remove your picture 1'));
    await editor.waitForNotice('Picture removed.');
    expect(editor.settings, defaults);
    expect(editor.studio.state.canUndo, isFalse);
    expect(control('Your picture 1'), findsNothing);
    expect(find.text('Upload'), findsOneWidget);
  });

  testWidgets('brings saved pictures back without changing the design', (tester) async {
    final editor = Editor(tester);
    final png = await file(tester);
    Directory('${editor.folder.path}/pictures').createSync();
    File('${editor.folder.path}/pictures/1700000000000000.png').writeAsBytesSync(png);
    await editor.open(phone);
    await editor.waitUntil('it is back', () => editor.pictures.state.pictures.isNotEmpty);
    await editor.tap(find.text('Picture'));
    expect(control('Your picture 1'), findsOneWidget);
    expect(editor.settings, defaults);
  });

  testWidgets('says so when a picture cannot be opened, and stays quiet when none is chosen', (
    tester,
  ) async {
    final editor = Editor(tester);
    await editor.open(phone);
    await editor.tap(find.text('Picture'));
    await editor.tap(control('Upload a picture'));
    expect(find.textContaining('picture could not'), findsNothing);

    editor.chooser.next = Uint8List(10);
    await editor.tap(control('Upload a picture'));
    await editor.waitForNotice('That picture could not be opened. Try a PNG or JPG.');
    expect(editor.settings, defaults);
  });

  testWidgets('adds a picture that was chosen before Android closed the app', (tester) async {
    final editor = Editor(tester);
    editor.chooser.lost[PicturePurpose.stamp] = await file(tester);
    await editor.open(phone);
    await editor.waitForNotice('Picture loaded.');
    expect(editor.settings.picture, isA<OwnStampPicture>());
  });

  testWidgets('copies the text of a QR code into the link field, as one undo step', (tester) async {
    final editor = Editor(tester);
    editor.chooser.next = await tester.runAsync(() async {
      final kit = StampKit();
      await kit.load();
      final stamp = await kit.draw(const StampSettings(link: 'hello there'));
      final image = await kit.renderer.toImage(stamp, scale: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    });
    await editor.open(phone);

    await editor.tap(control('Read QR code from a picture'));
    await editor.waitForNotice('Copied from your QR code.');
    expect(editor.settings, defaults.copyWith(link: 'hello there'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).first).controller.text,
      'hello there',
    );
    await editor.tap(control('Undo'));
    expect(editor.settings, defaults);

    editor.chooser.next = await file(tester);
    await editor.tap(control('Read QR code from a picture'));
    await editor.waitForNotice('No QR code found. Try a sharper or closer picture.');
    expect(editor.settings, defaults);
  });

  testWidgets('a mouse shows the remove button of any own picture', (tester) async {
    final editor = Editor(tester);
    final png = await file(tester);
    Directory('${editor.folder.path}/pictures').createSync();
    File('${editor.folder.path}/pictures/1700000000000000.png').writeAsBytesSync(png);
    await editor.open(const Size(1366, 1024));
    await editor.waitUntil('it is back', () => editor.pictures.state.pictures.isNotEmpty);
    expect(control('Remove your picture 1'), findsNothing);

    final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(control('Your picture 1')));
    await editor.settle();
    expect(control('Remove your picture 1'), findsOneWidget);
    expect(find.text('Your pictures are saved only in this app.'), findsOneWidget);
  });
}
