part of 'studio_bloc.dart';

final class StudioState extends Equatable {
  const StudioState(this.history);

  final EditHistory<StampSettings> history;

  StampSettings get settings => history.present;
  bool get canUndo => history.canUndo;
  bool get canRedo => history.canRedo;

  @override
  List<Object?> get props => [history];
}
