enum UpdateStatus {
  /// This is the newest version, or there is no way to know.
  none,

  /// The store has a newer version.
  available,

  /// The newer version is on the device, waiting to be installed.
  downloaded,
}

/// Gets new versions of the app from the store it came from.
abstract interface class AppUpdater {
  Future<UpdateStatus> check();

  /// Asks the person first. True once the new version is on the device, false if they said no.
  Future<bool> download();

  /// Restarts the app as the new version.
  Future<void> install();
}
