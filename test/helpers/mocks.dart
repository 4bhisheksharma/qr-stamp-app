import 'package:mocktail/mocktail.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';
import 'package:qr_stamp/features/print/domain/services/file_delivery.dart';
import 'package:qr_stamp/features/print/domain/services/print_file_maker.dart';
import 'package:qr_stamp/features/read_qr/domain/services/qr_picture_reader.dart';
import 'package:qr_stamp/features/stamp/domain/services/picture_sampler.dart';
import 'package:qr_stamp/features/stamp/domain/services/qr_encoder.dart';
import 'package:qr_stamp/features/stamp/domain/services/scan_checker.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/compose_artwork.dart';

class MockSoundPlayer extends Mock implements SoundPlayer {}

class MockQrEncoder extends Mock implements QrEncoder {}

class MockPictureSampler extends Mock implements PictureSampler {}

class MockStampRenderer extends Mock implements StampRenderer {}

class MockComposeArtwork extends Mock implements ComposeArtwork {}

class MockPrintFileMaker extends Mock implements PrintFileMaker {}

class MockFileDelivery extends Mock implements FileDelivery {}

class MockScanChecker extends Mock implements ScanChecker {}

class MockQrPictureReader extends Mock implements QrPictureReader {}

class MockOwnPictureRepository extends Mock implements OwnPictureRepository {}
