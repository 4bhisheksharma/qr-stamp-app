import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/app/app.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_view.dart';

import '../helpers/mocks.dart';
import '../helpers/print_fonts.dart';

void main() {
  setUpAll(loadPrintFonts);

  for (final window in const [Size(320, 568), Size(390, 844), Size(844, 390), Size(1280, 800)]) {
    testWidgets('draws and tests a stamp, shuffles and undoes at $window', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      addTearDown(tester.view.reset);
      final player = MockSoundPlayer();

      await tester.pumpWidget(QrStampApp(soundPlayer: player));
      await _waitForScan(tester);
      final first = _shownStamp(tester);
      expect(
        find.bySemanticsLabel('Preview of a QR code that opens ${AppInfo.authorUrl}'),
        findsOneWidget,
      );

      await tester.tap(find.text('Shuffle'));
      await tester.pump();
      await _waitForScan(tester);
      expect(_shownStamp(tester), isNot(first));
      verify(() => player.play(SoundEffect.shuffle)).called(1);

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await _waitForScan(tester);
      expect(_shownStamp(tester).scene.paper.color, first.scene.paper.color);

      await tester.tap(find.text('Sound on'));
      await tester.pump();
      verify(() => player.setMuted(muted: true)).called(1);
      expect(find.text('Sound off'), findsOneWidget);
    });
  }
}

StampArtwork _shownStamp(WidgetTester tester) =>
    tester.widget<StampView>(find.byType(StampView)).artwork;

/// Drawing and testing a stamp takes real time, which widget tests otherwise hold still.
Future<void> _waitForScan(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
    if (find.text('Scans well').evaluate().isNotEmpty) return;
  }
  fail('The stamp was never found to scan well.');
}
