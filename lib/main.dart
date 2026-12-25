import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_stamp/app/app.dart';
import 'package:qr_stamp/core/audio/soloud_sound_player.dart';
import 'package:qr_stamp/core/bloc/error_log.dart';
import 'package:qr_stamp/core/pictures/device_picture_chooser.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';
import 'package:qr_stamp/features/app_update/data/play_store_updater.dart';
import 'package:qr_stamp/features/pictures/data/file_own_picture_repository.dart';
import 'package:qr_stamp/features/print/data/device_file_delivery.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) Bloc.observer = const ErrorLog();
  if (kReleaseMode) debugPrint = (_, {wrapWidth}) {};
  LicenseRegistry.addLicense(_fontLicenses);

  final soundPlayer = SoLoudSoundPlayer();
  runApp(
    QrStampApp(
      soundPlayer: soundPlayer,
      pictureChooser: DevicePictureChooser(openFolder: getApplicationSupportDirectory),
      ownPictures: FileOwnPictureRepository(openFolder: getApplicationSupportDirectory),
      fileDelivery: const DeviceFileDelivery(),
      appUpdater: const PlayStoreUpdater(),
    ),
  );
  // The first screen does not wait for the sounds.
  await soundPlayer.load();
}

Stream<LicenseEntry> _fontLicenses() async* {
  for (final MapEntry(key: family, value: file) in AppFonts.licenses.entries) {
    yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(file));
  }
}
