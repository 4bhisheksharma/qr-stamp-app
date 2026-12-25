import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/app_update/data/play_store_updater.dart';
import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';

void main() {
  const channel = MethodChannel('de.ffuf.in_app_update/methods');
  const updater = PlayStoreUpdater();
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  /// Google's numbers: availability 1 no, 2 yes, 3 in progress. Install status 11 is downloaded.
  void storeAnswers({required int availability, int installStatus = 0, bool isAllowed = true}) =>
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {
          'updateAvailability': availability,
          'immediateAllowed': true,
          'flexibleAllowed': isAllowed,
          'installStatus': installStatus,
          'packageName': 'np.com.abhisheksharma.qr_stamp',
          'updatePriority': 0,
        },
      );

  test('reads what the store says', () async {
    storeAnswers(availability: 1);
    expect(await updater.check(), UpdateStatus.none);
    storeAnswers(availability: 2);
    expect(await updater.check(), UpdateStatus.available);
    storeAnswers(availability: 2, isAllowed: false);
    expect(await updater.check(), UpdateStatus.none);
    storeAnswers(availability: 3, installStatus: 11);
    expect(await updater.check(), UpdateStatus.downloaded);
  });

  test('there is no update for an app that did not come from the store', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'TASK_FAILURE', message: 'not owned'),
    );
    expect(await updater.check(), UpdateStatus.none);
  });

  test('knows whether the person agreed', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await updater.download(), isTrue);
    messenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'USER_DENIED_UPDATE'),
    );
    expect(await updater.download(), isFalse);
  });

  test('never asks on an iPhone', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(channel, (_) => fail('there is nothing to ask'));
    expect(await updater.check(), UpdateStatus.none);
  });
}
