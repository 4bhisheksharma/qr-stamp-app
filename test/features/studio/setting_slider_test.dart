import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/widgets/fader.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/usecases/shuffle_look.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_slider.dart';

import '../../helpers/mocks.dart';

void main() {
  late StudioBloc studio;
  late MockSoundPlayer player;
  late ScrollController scroll;

  double zoom() => studio.state.settings.zoom;
  final fader = find.byType(Fader);

  Future<void> show(WidgetTester tester) async {
    studio = StudioBloc(shuffleLook: ShuffleLook());
    player = MockSoundPlayer();
    scroll = ScrollController();
    addTearDown(studio.close);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: RepositoryProvider<SoundPlayer>.value(
            value: player,
            child: BlocProvider.value(
              value: studio,
              child: WindowScope(
                window: const Size(390, 844),
                child: Center(
                  child: SizedBox(
                    width: 213,
                    height: 200,
                    child: ListView(
                      controller: scroll,
                      children: const [SettingSlider(NumberField.zoom), SizedBox(height: 1000)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The cap travels 200 pixels, so each pixel is a hundredth of the range from 1 to 3.
  Offset along(WidgetTester tester, double pixels) =>
      tester.getBottomLeft(fader) + Offset(6.5 + pixels, -13);

  testWidgets('dragging the cap moves it by as much as the finger moved', (tester) async {
    await show(tester);
    // Held off-centre, which must not make it jump.
    final finger = await tester.startGesture(along(tester, 5));
    await finger.moveBy(const Offset(50, 0));
    await finger.moveBy(const Offset(50, 0));
    await finger.up();
    await tester.pump();
    expect(zoom(), closeTo(2, 0.011));

    studio.add(const StudioUndone());
    await tester.pump();
    expect(zoom(), 1, reason: 'one drag is one undo step');
    expect(studio.state.canUndo, isFalse);
  });

  testWidgets('a tap moves the cap there, and a second one resets it', (tester) async {
    await show(tester);
    await tester.tapAt(along(tester, 150));
    await tester.pump();
    expect(zoom(), closeTo(2.5, 0.011));

    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(along(tester, 100));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(along(tester, 100));
    await tester.pump();
    expect(zoom(), 1);

    studio.add(const StudioUndone());
    await tester.pump();
    expect(zoom(), closeTo(2.5, 0.011), reason: 'the double tap is one undo step');
  });

  testWidgets('two drags in quick succession are two undo steps', (tester) async {
    await show(tester);
    await tester.dragFrom(along(tester, 0), const Offset(60, 0));
    await tester.pump(const Duration(milliseconds: 100));
    final afterFirst = zoom();
    await tester.dragFrom(along(tester, 60), const Offset(60, 0));
    await tester.pump();
    expect(zoom(), greaterThan(afterFirst));

    studio.add(const StudioUndone());
    await tester.pump();
    expect(zoom(), afterFirst);
  });

  testWidgets('scrolling past it changes nothing', (tester) async {
    await show(tester);
    await tester.dragFrom(along(tester, 120), const Offset(3, -100));
    await tester.pump();
    expect(scroll.offset, greaterThan(50));
    expect(zoom(), 1);
    expect(studio.state.canUndo, isFalse);
  });

  testWidgets('follows the keyboard', (tester) async {
    await show(tester);
    final track = find.descendant(of: fader, matching: find.byType(CustomPaint));
    Focus.of(tester.element(track)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(zoom(), 1.02);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(zoom(), 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(zoom(), 1);
  });

  testWidgets('can be adjusted with a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    final node = find.semantics.byLabel('Zoom');
    expect(node, findsOne);
    expect(node.evaluate().single.value, '1.0x');
    tester.semantics.performAction(node, SemanticsAction.increase);
    await tester.pump();
    expect(zoom(), 1.1);
    tester.semantics.performAction(node, SemanticsAction.decrease);
    await tester.pump();
    expect(zoom(), 1);
    semantics.dispose();
  });

  testWidgets('clicks as it passes its notches', (tester) async {
    await show(tester);
    await tester.tapAt(along(tester, 100));
    await tester.pump();
    verify(() => player.playNotch(12)).called(1);
  });
}
