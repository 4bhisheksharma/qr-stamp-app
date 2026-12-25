import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/features/stamp/domain/entities/scan_score.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/mocks.dart';
import '../../helpers/stamp_kit.dart';

void main() {
  const settle = Duration(milliseconds: 300);
  final kit = StampKit();
  final checker = MockScanChecker();
  late StampArtwork older;
  late StampArtwork newer;

  setUpAll(() async {
    await kit.load();
    older = await kit.draw(const StampSettings(link: 'older'));
    newer = await kit.draw(const StampSettings(link: 'newer'));
    registerFallbackValue(older);
  });
  tearDown(() => reset(checker));

  void readable(int views) =>
      when(() => checker.check(any()))
          .thenAnswer((_) async => ScanScore(readable: views, total: 4));

  for (final (views, status) in const [
    (4, ScanStatus.good),
    (3, ScanStatus.weak),
    (1, ScanStatus.weak),
    (0, ScanStatus.lost),
  ]) {
    blocTest<ScanBloc, ScanState>(
      'says "${status.title}" when $views of 4 views can be read',
      setUp: () => readable(views),
      build: () => ScanBloc(checker: checker),
      act: (bloc) => bloc.add(ScanRequested(older)),
      wait: settle,
      expect: () => [ScanState(ScanStatus.checking), ScanState(status)],
    );
  }

  blocTest<ScanBloc, ScanState>(
    'only tests the stamp that edits settle on',
    setUp: () => readable(4),
    build: () => ScanBloc(checker: checker),
    act: (bloc) async {
      bloc.add(ScanRequested(older));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(ScanRequested(newer));
    },
    wait: settle,
    verify: (_) => verify(() => checker.check(captureAny())).captured.single == newer,
  );

  blocTest<ScanBloc, ScanState>(
    'says why there is nothing to test',
    build: () => ScanBloc(checker: checker),
    act: (bloc) => bloc
      ..add(const ScanRequested(StampWithoutLink()))
      ..add(const ScanRequested(StampLinkTooLong())),
    expect: () => const [ScanState(ScanStatus.noLink), ScanState(ScanStatus.linkTooLong)],
    verify: (_) => verifyNever(() => checker.check(any())),
  );
}
