part of 'scan_bloc.dart';

sealed class ScanEvent extends Equatable {
  const ScanEvent();
}

/// There is a new stamp to test.
final class ScanRequested extends ScanEvent {
  const ScanRequested(this.result);

  final StampResult result;

  @override
  List<Object?> get props => [result];
}
