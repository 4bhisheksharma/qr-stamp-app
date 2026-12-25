part of 'printer_bloc.dart';

sealed class PrinterState extends Equatable {
  const PrinterState();

  /// What lies in the tray. It stays as it was printed, even if the design changes later.
  PrintJob? get job => null;

  @override
  List<Object?> get props => [job];
}

final class PrinterReady extends PrinterState {
  const PrinterReady();
}

final class PrinterRunning extends PrinterState {
  const PrinterRunning(this.job);

  @override
  final PrintJob job;
}

final class PrinterDone extends PrinterState {
  const PrinterDone(this.job, this.file);

  @override
  final PrintJob job;
  final PrintedFile file;

  @override
  List<Object?> get props => [job, file];
}

/// The last job did not work. The printer is ready for another.
final class PrinterFailed extends PrinterState {
  const PrinterFailed();
}
