import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';

/// Updates from Google Play. The App Store has nothing like it, so other devices never have one.
class PlayStoreUpdater implements AppUpdater {
  const PlayStoreUpdater();

  @override
  Future<UpdateStatus> check() async {
    if (defaultTargetPlatform != TargetPlatform.android) return UpdateStatus.none;
    try {
      final update = await InAppUpdate.checkForUpdate();
      if (update.installStatus == InstallStatus.downloaded) return UpdateStatus.downloaded;
      final isAvailable = update.updateAvailability == UpdateAvailability.updateAvailable;
      return isAvailable && update.flexibleUpdateAllowed
          ? UpdateStatus.available
          : UpdateStatus.none;
    } on PlatformException catch (error) {
      // Google Play only knows apps that it installed itself, and has to be on the device.
      debugPrint('No update check: ${error.message}');
      return UpdateStatus.none;
    }
  }

  @override
  Future<bool> download() async =>
      await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;

  @override
  Future<void> install() => InAppUpdate.completeFlexibleUpdate();
}
