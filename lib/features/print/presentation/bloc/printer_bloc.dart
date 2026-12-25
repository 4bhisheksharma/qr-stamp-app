import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/services/print_file_maker.dart';

part 'printer_event.dart';
part 'printer_state.dart';

/// Prints one job at a time.
class PrinterBloc extends Bloc<PrinterEvent, PrinterState> {
  PrinterBloc({required this._maker}) : super(const PrinterReady()) {
    on<PrinterStarted>(_onStarted, transformer: droppable());
  }

  /// How long the paper takes to feed out. The printer's sound was made to last as long.
  static const runTime = Duration(seconds: 2);

  final PrintFileMaker _maker;

  Future<void> _onStarted(PrinterStarted event, Emitter<PrinterState> emit) async {
    final job = event.job;
    emit(PrinterRunning(job));
    try {
      final making = _maker.make(job);
      await Future.wait([making, Future<void>.delayed(runTime)], eagerError: true);
      final file = PrintedFile(bytes: await making, name: job.name, type: job.type);
      emit(PrinterDone(job, file));
    } on Object catch (error, stack) {
      addError(error, stack);
      emit(const PrinterFailed());
    }
  }
}
