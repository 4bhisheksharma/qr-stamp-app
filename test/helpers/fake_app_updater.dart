import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';

/// A store that has whatever a test says it has.
class FakeAppUpdater implements AppUpdater {
  UpdateStatus status = UpdateStatus.none;

  /// Whether the person agrees to download it.
  bool agrees = true;
  Object? error;
  final calls = <String>[];

  void _called(String name) {
    calls.add(name);
    if (error case final error?) throw error;
  }

  @override
  Future<UpdateStatus> check() async {
    _called('check');
    return status;
  }

  @override
  Future<bool> download() async {
    _called('download');
    return agrees;
  }

  @override
  Future<void> install() async => _called('install');
}
