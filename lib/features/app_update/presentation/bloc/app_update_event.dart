part of 'app_update_bloc.dart';

sealed class AppUpdateEvent extends Equatable {
  const AppUpdateEvent();

  @override
  List<Object?> get props => [];
}

final class AppUpdateChecked extends AppUpdateEvent {
  const AppUpdateChecked();
}

final class AppUpdateInstallPressed extends AppUpdateEvent {
  const AppUpdateInstallPressed();
}

final class AppUpdateLaterPressed extends AppUpdateEvent {
  const AppUpdateLaterPressed();
}
