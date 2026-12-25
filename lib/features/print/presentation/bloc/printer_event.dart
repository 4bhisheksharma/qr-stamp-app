part of 'printer_bloc.dart';

sealed class PrinterEvent extends Equatable {
  const PrinterEvent();
}

final class PrinterStarted extends PrinterEvent {
  const PrinterStarted(this.job);

  final PrintJob job;

  @override
  List<Object?> get props => [job];
}
