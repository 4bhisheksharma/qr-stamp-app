import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/mocks.dart';
import '../../helpers/stamp_kit.dart';

void main() {
  final maker = MockPrintFileMaker();
  final bytes = Uint8List.fromList([1, 2, 3]);
  late final StampArtwork artwork;
  PrintJob job() => PrintJob(
    artwork: artwork,
    settings: const PrintSettings(format: PrintFormat.sheet),
    caption: 'Hi',
  );
  late final PrintJob first;
  setUpAll(() async {
    final kit = StampKit();
    await kit.load();
    artwork = await kit.draw(const StampSettings());
    first = job();
    registerFallbackValue(first);
  });
  setUp(() => reset(maker));

  testWidgets('hands over the file once the paper is out, however soon it was made', (
    tester,
  ) async {
    when(() => maker.make(any())).thenAnswer((_) async => bytes);
    final printer = PrinterBloc(maker: maker)..add(PrinterStarted(first));
    await tester.pump();
    expect(printer.state, PrinterRunning(first));

    // Pulling again meanwhile does nothing.
    printer.add(PrinterStarted(job()));
    await tester.pump(PrinterBloc.runTime - const Duration(milliseconds: 1));
    expect(printer.state, PrinterRunning(first));
    await tester.pump(const Duration(milliseconds: 1));
    final done = printer.state as PrinterDone;
    expect(done.job, first);
    expect(done.file.bytes, bytes);
    expect(done.file.fullName, 'qr-stamp-hi.pdf');
    verify(() => maker.make(any())).called(1);
    // Waiting for this would take the clock that the test holds still.
    unawaited(printer.close());
  });

  blocTest<PrinterBloc, PrinterState>(
    'clears the tray when printing does not work',
    setUp: () => when(() => maker.make(any())).thenAnswer((_) async => throw StateError('no')),
    build: () => PrinterBloc(maker: maker),
    act: (bloc) => bloc.add(PrinterStarted(first)),
    expect: () => [PrinterRunning(first), const PrinterFailed()],
    errors: () => [isStateError],
  );
}
