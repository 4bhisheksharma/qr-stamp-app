import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/app/app.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';

import '../helpers/mocks.dart';

void main() {
  for (final window in const [Size(320, 568), Size(390, 844), Size(844, 390), Size(1280, 800)]) {
    testWidgets('starts, shuffles and undoes at $window', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      addTearDown(tester.view.reset);
      final player = MockSoundPlayer();

      await tester.pumpWidget(QrStampApp(soundPlayer: player));
      await tester.pumpAndSettle();
      expect(find.text('Dare you to scan'), findsOneWidget);

      await tester.tap(find.text('Shuffle'));
      await tester.pumpAndSettle();
      expect(find.text('Dare you to scan'), findsNothing);
      verify(() => player.play(SoundEffect.shuffle)).called(1);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Dare you to scan'), findsOneWidget);

      await tester.tap(find.text('Sound on'));
      await tester.pumpAndSettle();
      verify(() => player.setMuted(muted: true)).called(1);
      expect(find.text('Sound off'), findsOneWidget);
    });
  }
}
