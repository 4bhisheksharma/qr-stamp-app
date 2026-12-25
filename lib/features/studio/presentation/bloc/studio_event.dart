part of 'studio_bloc.dart';

sealed class StudioEvent extends Equatable {
  const StudioEvent();

  @override
  List<Object?> get props => [];
}

/// A one-off choice, such as pressing a key.
final class StudioSettingsChanged extends StudioEvent {
  const StudioSettingsChanged(this.settings);

  final StampSettings settings;

  @override
  List<Object?> get props => [settings];
}

/// A slider that is still moving. The move ends with [StudioEditSettled].
final class StudioNumberAdjusted extends StudioEvent {
  const StudioNumberAdjusted(this.field, this.value);

  final NumberField field;
  final double value;

  @override
  List<Object?> get props => [field, value];
}

/// A text field being typed in. The edit ends with [StudioEditSettled].
final class StudioWordsEdited extends StudioEvent {
  const StudioWordsEdited(this.field, this.value);

  final WordField field;
  final String value;

  @override
  List<Object?> get props => [field, value];
}

/// The slider was let go or the text field was left, so the next change is a new undo step.
final class StudioEditSettled extends StudioEvent {
  const StudioEditSettled();
}

final class StudioUndone extends StudioEvent {
  const StudioUndone();
}

final class StudioRedone extends StudioEvent {
  const StudioRedone();
}

final class StudioShuffled extends StudioEvent {
  const StudioShuffled();
}

/// Resets the whole design but keeps the link.
final class StudioRestarted extends StudioEvent {
  const StudioRestarted();
}

final class StudioSectionReset extends StudioEvent {
  const StudioSectionReset(this.section);

  final StudioSection section;

  @override
  List<Object?> get props => [section];
}
