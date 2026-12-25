import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/read_qr/presentation/bloc/read_qr_bloc.dart';

import '../../helpers/fake_picture_chooser.dart';
import '../../helpers/mocks.dart';

void main() {
  final file = Uint8List(1);
  late FakePictureChooser chooser;
  late MockQrPictureReader reader;
  setUp(() {
    chooser = FakePictureChooser()..next = file;
    reader = MockQrPictureReader();
  });
  ReadQrBloc build() => ReadQrBloc(chooser: chooser, reader: reader);

  blocTest(
    'tells about the same text again when the same code is read twice',
    build: build,
    setUp: () => when(() => reader.read(file)).thenAnswer((_) async => 'hello'),
    act: (bloc) async {
      bloc.add(const ReadQrPressed());
      await pumpEventQueue();
      bloc.add(const ReadQrPressed());
    },
    skip: 1,
    expect: () => const [ReadQrFound('hello'), ReadQrIdle(), ReadQrFound('hello')],
  );

  blocTest(
    'only mentions a search that takes a while',
    build: build,
    setUp: () =>
        when(() => reader.read(file))
            .thenAnswer((_) => Future.delayed(const Duration(milliseconds: 600))),
    act: (bloc) => bloc.add(const ReadQrPressed()),
    wait: const Duration(milliseconds: 700),
    expect: () => const [ReadQrIdle(), ReadQrSearching(), ReadQrMissing()],
  );

  blocTest(
    'says so when the picture cannot be opened, every time',
    build: build,
    setUp: () => when(() => reader.read(file)).thenThrow(const UnreadablePicture()),
    act: (bloc) async {
      bloc.add(const ReadQrPressed());
      await pumpEventQueue();
      bloc.add(const ReadQrPressed());
    },
    verify: (bloc) => expect(bloc.state, const ReadQrUnreadable()),
    skip: 1,
    expect: () => const [ReadQrUnreadable(), ReadQrIdle(), ReadQrUnreadable()],
  );

  blocTest(
    'stays quiet when nothing was chosen',
    build: build,
    setUp: () => chooser.next = null,
    act: (bloc) => bloc
      ..add(const ReadQrOpened())
      ..add(const ReadQrPressed()),
    expect: () => const <ReadQrState>[],
  );

  blocTest(
    'reads a picture that was chosen before Android closed the app',
    build: build,
    setUp: () {
      chooser.lost[PicturePurpose.readQr] = file;
      when(() => reader.read(file)).thenAnswer((_) async => 'hello');
    },
    act: (bloc) => bloc.add(const ReadQrOpened()),
    skip: 1,
    expect: () => const [ReadQrFound('hello')],
  );
}
