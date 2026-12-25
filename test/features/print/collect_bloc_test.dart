import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/services/file_delivery.dart';
import 'package:qr_stamp/features/print/presentation/bloc/collect_bloc.dart';

import '../../helpers/mocks.dart';

void main() {
  final delivery = MockFileDelivery();
  final file = PrintedFile(bytes: Uint8List(1), name: 'x', type: PrintedFileType.png);
  setUp(() => reset(delivery));

  void check(
    String what, {
    required void Function() given,
    required CollectEvent when,
    required List<CollectState> then,
    bool hasError = false,
  }) => blocTest<CollectBloc, CollectState>(
    what,
    setUp: given,
    build: () => CollectBloc(delivery: delivery),
    seed: CollectCopied.new,
    act: (bloc) => bloc.add(when),
    expect: () => [const CollectIdle(), ...then],
    errors: () => [if (hasError) isStateError],
  );

  check(
    'says that a file was saved',
    given: () => when(() => delivery.save(file)).thenAnswer((_) async => true),
    when: CollectSavePressed(file),
    then: const [CollectSaved(PrintedFileType.png)],
  );
  check(
    'stays quiet when the person changes their mind',
    given: () => when(() => delivery.save(file)).thenAnswer((_) async => false),
    when: CollectSavePressed(file),
    then: const [],
  );
  check(
    'explains that photos are not allowed',
    given: () =>
        when(() => delivery.save(file)).thenAnswer((_) async => throw const PhotosNotAllowed()),
    when: CollectSavePressed(file),
    then: const [CollectNotAllowed()],
  );
  check(
    'says that saving did not work',
    given: () => when(() => delivery.save(file)).thenAnswer((_) async => throw StateError('full')),
    when: CollectSavePressed(file),
    then: const [CollectSaveFailed()],
    hasError: true,
  );
  check(
    'says so every time a picture is copied',
    given: () => when(() => delivery.copy(file)).thenAnswer((_) async {}),
    when: CollectCopyPressed(file),
    then: const [CollectCopied()],
  );
  check(
    'says that copying did not work',
    given: () => when(() => delivery.copy(file)).thenAnswer((_) async => throw StateError('no')),
    when: CollectCopyPressed(file),
    then: const [CollectCopyFailed()],
    hasError: true,
  );
}
