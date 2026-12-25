part of 'section_bloc.dart';

sealed class SectionEvent extends Equatable {
  const SectionEvent();
}

final class SectionOpened extends SectionEvent {
  const SectionOpened(this.section);

  final StudioSection section;

  @override
  List<Object?> get props => [section];
}
