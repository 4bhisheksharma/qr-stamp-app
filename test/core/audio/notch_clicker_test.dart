import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/notch_clicker.dart';

import '../../helpers/mocks.dart';

void main() {
  const pause = Duration(milliseconds: 40);
  late MockSoundPlayer player;
  late NotchClicker clicker;

  setUp(() {
    player = MockSoundPlayer();
    clicker = NotchClicker(player);
  });

  test('clicks once per notch', () async {
    clicker.moveTo(0.5);
    await Future<void>.delayed(pause);
    clicker.moveTo(0.505);
    await Future<void>.delayed(pause);
    clicker.moveTo(1);
    verifyInOrder([() => player.playNotch(12), () => player.playNotch(24)]);
    verifyNoMoreInteractions(player);
  });

  test('skips notches in a fast drag', () {
    for (var i = 0; i <= 24; i++) {
      clicker.moveTo(i / 24);
    }
    verify(() => player.playNotch(0)).called(1);
    verifyNoMoreInteractions(player);
  });
}
