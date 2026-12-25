part of 'collect_bloc.dart';

sealed class CollectEvent extends Equatable {
  const CollectEvent(this.file);

  final PrintedFile file;

  @override
  List<Object?> get props => [file];
}

final class CollectSavePressed extends CollectEvent {
  const CollectSavePressed(super.file);
}

final class CollectCopyPressed extends CollectEvent {
  const CollectCopyPressed(super.file);
}
