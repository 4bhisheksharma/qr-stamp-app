import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/features/stamp/data/package_qr_encoder.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/data/stamp_picture_repository.dart';
import 'package:qr_stamp/features/stamp/domain/entities/picture_look.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/build_scene.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/compose_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const start = StampSettings();
  late MockPictureSampler sampler;
  late MockQrEncoder encoder;
  late ComposeArtwork compose;

  setUpAll(() async {
    registerFallbackValue(PictureLook.of(start));
    registerFallbackValue(
      await StampPictureRepository(MockOwnPictureRepository()).load(start.picture),
    );
  });

  setUp(() {
    sampler = MockPictureSampler();
    encoder = MockQrEncoder();
    when(() => encoder.encode(any(), minVersion: any(named: 'minVersion'))).thenAnswer(
      (call) => const PackageQrEncoder().encode(
        call.positionalArguments.first as String,
        minVersion: call.namedArguments[#minVersion] as int,
      ),
    );
    when(() => sampler.brightnessOf(any(), any(), modules: any(named: 'modules')))
        .thenAnswer((call) async {
          final modules = call.namedArguments[#modules] as int;
          return Float32List(modules * modules);
        });
    compose = ComposeArtwork(
      encoder: encoder,
      pictures: StampPictureRepository(MockOwnPictureRepository()),
      sampler: sampler,
      buildScene: const BuildScene(PainterTextMeasurer()),
    );
  });

  VerificationResult measured() =>
      verify(() => sampler.brightnessOf(any(), any(), modules: any(named: 'modules')));
  VerificationResult encoded() =>
      verify(() => encoder.encode(any(), minVersion: any(named: 'minVersion')));

  test('does not repeat slow work for changes that do not affect it', () async {
    await compose(start);
    await compose(start.copyWith(dotSize: 0.5));
    await compose(start.copyWith(ink: InkColor.navy, caption: 'Hi'));
    measured().called(1);
    encoded().called(1);

    await compose(start.copyWith(brightness: 1.3));
    measured().called(1);
    verifyNever(() => encoder.encode(any(), minVersion: any(named: 'minVersion')));

    await compose(start.copyWith(brightness: 1.3, detail: CodeDetail.fine));
    measured().called(1);
    encoded().called(1);
  });

  test('finer detail means a larger code', () async {
    final sizes = [
      for (final detail in CodeDetail.values)
        (await compose(start.copyWith(link: 'hi', detail: detail)) as StampArtwork).scene.modules,
    ];
    expect(sizes, [29, 41, 53]);
  });

  test('explains why there is no stamp', () async {
    expect(await compose(start.copyWith(link: '  ')), isA<StampWithoutLink>());
    expect(await compose(start.copyWith(link: 'x' * 1300)), isA<StampLinkTooLong>());
  });

  test('spaces around the link do not end up in the code', () async {
    final artwork = await compose(start.copyWith(link: ' https://example.com ')) as StampArtwork;
    expect(artwork.link, 'https://example.com');
  });
}
