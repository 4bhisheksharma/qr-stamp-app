import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/mocks.dart';

void main() {
  const first = StampSettings(link: 'first');
  const second = StampSettings(link: 'second');
  const third = StampSettings(link: 'third');
  late MockStampRenderer renderer;
  late MockComposeArtwork compose;

  setUp(() {
    renderer = MockStampRenderer();
    compose = MockComposeArtwork();
    when(renderer.load).thenAnswer((_) async {});
  });

  ArtworkBloc build() => ArtworkBloc(renderer: renderer, composeArtwork: compose);

  blocTest<ArtworkBloc, ArtworkState>(
    'reports what came of the design',
    setUp: () => when(() => compose(first)).thenAnswer((_) async => const StampLinkTooLong()),
    build: build,
    act: (bloc) => bloc.add(const ArtworkRequested(first)),
    expect: () => const [ArtworkState(StampLinkTooLong())],
  );

  test('while one stamp is drawn, only the newest design waits', () async {
    final slow = Completer<StampResult>();
    when(() => compose(first)).thenAnswer((_) => slow.future);
    when(() => compose(third)).thenAnswer((_) async => const StampLinkTooLong());
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(const ArtworkRequested(first));
    await pumpEventQueue();
    bloc
      ..add(const ArtworkRequested(second))
      ..add(const ArtworkRequested(third));
    await pumpEventQueue();
    slow.complete(const StampWithoutLink());

    await expectLater(
      bloc.stream,
      emitsInOrder(const [ArtworkState(StampWithoutLink()), ArtworkState(StampLinkTooLong())]),
    );
    verifyNever(() => compose(second));
  });
}
