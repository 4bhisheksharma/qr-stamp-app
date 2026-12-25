import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';

part 'app_update_event.dart';
part 'app_update_state.dart';

/// Looks for a new version once per start. It downloads while the person keeps working, and is
/// only installed when they say so. After "Later", the next start offers it again.
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc({required this._updater}) : super(AppUpdateState.idle) {
    on<AppUpdateChecked>(_onChecked);
    on<AppUpdateInstallPressed>(_onInstallPressed);
    on<AppUpdateLaterPressed>((_, emit) => emit(AppUpdateState.idle));
  }

  final AppUpdater _updater;

  Future<void> _onChecked(AppUpdateChecked event, Emitter<AppUpdateState> emit) async {
    try {
      final isReady = switch (await _updater.check()) {
        UpdateStatus.none => false,
        UpdateStatus.available => await _updater.download(),
        UpdateStatus.downloaded => true,
      };
      if (isReady) emit(AppUpdateState.ready);
    } on Object catch (error, stack) {
      // Not worth a message: the app works, and the next start tries again.
      addError(error, stack);
    }
  }

  Future<void> _onInstallPressed(
    AppUpdateInstallPressed event,
    Emitter<AppUpdateState> emit,
  ) async {
    emit(AppUpdateState.idle);
    try {
      await _updater.install();
    } on Object catch (error, stack) {
      addError(error, stack);
    }
  }
}
