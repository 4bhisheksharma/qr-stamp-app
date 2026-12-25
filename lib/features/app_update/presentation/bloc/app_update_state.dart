part of 'app_update_bloc.dart';

enum AppUpdateState {
  /// Nothing to tell the person.
  idle,

  /// A new version is on the device and can be installed.
  ready,
}
