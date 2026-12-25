part of 'read_qr_bloc.dart';

sealed class ReadQrState extends Equatable {
  const ReadQrState();

  @override
  List<Object?> get props => [];
}

final class ReadQrIdle extends ReadQrState {
  const ReadQrIdle();
}

/// It is taking long enough to say so.
final class ReadQrSearching extends ReadQrState {
  const ReadQrSearching();
}

final class ReadQrFound extends ReadQrState {
  const ReadQrFound(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// There is no code in the picture, or none clear enough.
final class ReadQrMissing extends ReadQrState {
  const ReadQrMissing();
}

final class ReadQrUnreadable extends ReadQrState {
  const ReadQrUnreadable();
}
