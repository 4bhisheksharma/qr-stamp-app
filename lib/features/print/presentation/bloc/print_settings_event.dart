part of 'print_settings_bloc.dart';

sealed class PrintSettingsEvent extends Equatable {
  const PrintSettingsEvent();
}

final class PrintSettingsChanged extends PrintSettingsEvent {
  const PrintSettingsChanged(this.settings);

  final PrintSettings settings;

  @override
  List<Object?> get props => [settings];
}
