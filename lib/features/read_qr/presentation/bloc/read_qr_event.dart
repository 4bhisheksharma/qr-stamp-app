part of 'read_qr_bloc.dart';

sealed class ReadQrEvent extends Equatable {
  const ReadQrEvent();

  @override
  List<Object?> get props => [];
}

/// The app has started.
final class ReadQrOpened extends ReadQrEvent {
  const ReadQrOpened();
}

final class ReadQrPressed extends ReadQrEvent {
  const ReadQrPressed();
}
