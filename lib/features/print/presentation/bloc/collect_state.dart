part of 'collect_bloc.dart';

sealed class CollectState extends Equatable {
  const CollectState();

  @override
  List<Object?> get props => [];
}

final class CollectIdle extends CollectState {
  const CollectIdle();
}

final class CollectSaved extends CollectState {
  const CollectSaved(this.type);

  final PrintedFileType type;

  @override
  List<Object?> get props => [type];
}

final class CollectCopied extends CollectState {
  const CollectCopied();
}

/// The person does not let the app add to their photos.
final class CollectNotAllowed extends CollectState {
  const CollectNotAllowed();
}

final class CollectSaveFailed extends CollectState {
  const CollectSaveFailed();
}

final class CollectCopyFailed extends CollectState {
  const CollectCopyFailed();
}
