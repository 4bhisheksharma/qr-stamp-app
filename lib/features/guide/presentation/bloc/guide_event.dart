part of 'guide_bloc.dart';

sealed class GuideEvent extends Equatable {
  const GuideEvent();

  @override
  List<Object?> get props => [];
}

final class GuideNextPressed extends GuideEvent {
  const GuideNextPressed();
}

final class GuideBackPressed extends GuideEvent {
  const GuideBackPressed();
}
